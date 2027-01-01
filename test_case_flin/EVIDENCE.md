# Cara mengecek jawaban FLIN

Buka [daftar metrik](BUKTI_METRIK.md) untuk melihat query per nomor atau [CSV jawaban](evidence_local/output/answers_template.csv) untuk melihat semua angka. Hasil ini dihitung di komputer lokal.

## Contoh M13

Berapa pembayaran yang masuk di Indonesia selama November 2026?

1. Buka [data pembayaran](evidence_local/output/ev_payment.csv). Pilih scope ID dan tanggal local_day selama November 2026.
2. Pilih valid = 1 agar transaksi ganda dan pembayaran yang dibatalkan tidak ikut dihitung.
3. Jumlahkan amount. Hasilnya Rp2.979.235.000. Bandingkan dengan [query M13](analyses/evidence_answer/ev_M13.sql).

Untuk M14 sampai M18, pakai scenario = clean di [jadwal cicilan](evidence_local/output/ev_instalment.csv) dan [ringkasan pinjaman](evidence_local/output/ev_snapshot.csv). Pilih raw untuk melihat hasil sebelum koreksi. Jangan menjumlahkan kedua skenario karena pinjaman yang sama akan terhitung dua kali.

## Cara menghitung tiap metrik

| ID | Dasar pemeriksaan |
|---|---|
| M01–M06 | int_crm_leads_flagged menyandingkan seluruh lead dengan int_crm_leads_distinct_people yang bergantung pada int_crm_leads_exc_test. Lead yang tidak ada di hasil penyaringan dianggap QA. M04 menghitung nomor dengan lebih dari satu identitas. M05 memakai customer_id karya Anda. Angka belakang email tidak dihapus untuk menggabungkan orang. M06 memakai tanggal lokal. |
| M07–M10 | int_application_override memakai app_id dan national_id_hash. int_loans_adjusted memakai tenor_month dari stg_loans. Khusus paket ini, pokok PH di atas 10 kali permintaan ditandai. Pokok dan cicilan dibagi 100 pada skenario bersih. Asumsi unit perlu verifikasi LMS. |
| M11–M13 | int_payment_status memberi nomor salinan setiap payment_id, menghubungkan reversal_of dan memakai batas akhir 30 November lokal. OVO dianggap sudah WIB meski berlabel Z. Aturan ini hipotesis dari pola waktu, sehingga tanggal alternatif disimpan. |
| M14a–M14e | fct_instalments mengalokasikan pembayaran kumulatif ke cicilan tertua. Batas pelunasan adalah nomor cicilan dikali angsuran dikurangi 1.000 IDR atau 10 PHP. fct_loan_snapshot hanya menghitung pinjaman aktif untuk kelompok DPD. |
| M15–M18 | M15 memakai seluruh cicilan jatuh tempo Oktober. Cicilan ke-6 harus jatuh tempo paling lambat 31 Oktober untuk M16. M17 mencakup yang pernah terlambat setidaknya 30 hari dalam enam cicilan pertama. M18 memakai pinjaman matang sebagai penyebut. CSV menyimpan rasio 0–1. |
| M19–M20 | Bandingkan policy_override hasil aturan keputusan dengan override_flag asli di int_application_override. |
| M23a–M23d | int_bureau_tradelines menyamakan alias lalu memasangkan satu per satu berdasarkan aplikasi, identitas, pemberi pinjaman, tanggal pembukaan dan jenis P2P. Jika ada beberapa kandidat, urutkan menurut saldo. Pertahankan CLIK. Tinjau selisih di atas 3%. Sumber ev_bureau_input menunjuk clik_facilities karena deklarasi flin lama memakai clik_responses. Pastikan known_aliases berupa ARRAY STRING. |
| M24 | ingest_debt_reco.py membaca dua bentuk dokumen OCR, memperbaiki karakter angka dan mengonversi jt. int_ocr_reconciliation mencocokkan app_id, pendapatan dan kewajiban. Nama file yang pendapatannya berbeda ada di notes. |
| M25 | debt_reco_loans menyimpan biaya efektif tiap utang dan alasan kelayakan. debt_reco_policy berisi pilihan tenor. int_debt_options menghitung pokok, cicilan, FOIR dan biaya total. mart_metrics memilih tenor terpendek yang lolos. [Perbandingan pilihan](evidence_local/output/ev_options.csv) juga memuat dua kolom bunga efektif yang dihitung pemeriksa lokal. |

**Asumsi M25.** Penghitungan Python mencari bunga dari pembayaran tetap dan saldo, dengan biaya tahunan (1+r)^12 - 1. Tanpa tenor atau pembayaran, biaya tidak diketahui. Hanya utang lancar tanpa jaminan dengan biaya terukur di atas bunga dasar yang menjadi kandidat. Tunggakan 1–89 hari menghentikan persetujuan otomatis. Kasus 90+ masuk negosiasi terpisah. Sewa, kewajiban tetap dan cicilan yang tersisa masuk FOIR. Pokok memuat penalti pelunasan dan biaya yang dikapitalisasi. Ini simulasi dengan asumsi tambahan, bukan keputusan kredit resmi. Lihat tabel debt_reco_loans untuk rincian utang per kasus.

## Menjalankan dari folder test_case_flin

Untuk memeriksa data di komputer, jalankan perintah ini. Python memerlukan pandas dan Jinja2.

~~~powershell
python -B evidence_local/check.py
~~~

Pemeriksaan lokal menggunakan SQLite. Jika model staging berubah, perbarui juga logika pembacaan CSV di check.py. Hasil lokal belum membuktikan bahwa query bisa dijalankan di BigQuery.

## Memuat data ke BigQuery

Sebelum memakai opsi --upload, pastikan dataset dev memang tujuan Anda. Program mengganti isi lima tabel secara berurutan. Jika salah satu gagal, tabel yang sudah dimuat tidak otomatis kembali ke versi lama.

| Fungsi Python | Tabel tujuan |
|---|---|
| extract_debt_reco | debt_reco_cases, debt_reco_loans, debt_reco_policy |
| extract_documents | ocr_documents |
| extract_template | answer_metrics |

Jalankan satu per satu. Lanjutkan ke dbt hanya setelah kelima tabel berhasil dimuat. Tidak perlu menjalankan dbt seed.

~~~powershell
python -B ../ingest_data/ingest_debt_reco.py --upload
dbt run --select +mart_answers
dbt test --select ev_complete ev_quality
dbt show --select mart_answers --limit 52
~~~

Simpan target/run_results.json setiap selesai menjalankan perintah dbt jika perlu bukti eksekusi. Dua tes di atas hanya memeriksa model jawaban. Di models/staging/schema.yml, tes payment_date masih merujuk kolom yang belum tersedia dan tes unique pada payment_id akan menemukan duplikasi di data sumber.
