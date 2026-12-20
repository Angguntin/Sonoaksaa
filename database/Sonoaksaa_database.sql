-- =====================================================================
-- Sonoaksa: struktur dan data awal database MySQL / MariaDB
-- Cara pakai (phpMyAdmin): buat database kosong (mis. sonoaksa) dengan
-- penyortiran utf8mb4_unicode_ci, pilih database itu, tab "Import", pilih
-- file ini, klik "Kirim". Via terminal:  mysql -u USER -p NAMA_DB < sonoaksa_database.sql
-- Butuh MySQL 5.7+ atau MariaDB 10.3+.
-- Catatan: file ini hanya membuat database. Situs belum membacanya sampai
-- ada program server (PHP atau Node.js) yang menghubungkan situs ke database ini.
-- =====================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS riwayat, halaman, naskah, pengguna;
SET FOREIGN_KEY_CHECKS=1;

-- Akun petugas, filolog, dan admin
CREATE TABLE pengguna (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  username    VARCHAR(50)  NOT NULL,
  nama        VARCHAR(100) NOT NULL,
  sandi_hash  VARCHAR(255) NOT NULL,            -- simpan HASH, jangan sandi asli
  peran       ENUM('petugas','filolog','admin') NOT NULL,
  dibuat      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Satu baris per naskah. Kode katalog (SA-xxxx) = 'SA-' + 4 angka terakhir id.
CREATE TABLE naskah (
  id         BIGINT UNSIGNED NOT NULL,          -- sama dengan id di situs (contoh 1, atau cap waktu)
  judul      VARCHAR(255) NOT NULL,
  jenis      VARCHAR(50)  NOT NULL DEFAULT '',  -- Serat, Babad, Primbon, dan lain-lain
  abad       VARCHAR(10)  NOT NULL DEFAULT '',
  bahasa     VARCHAR(50)  NOT NULL DEFAULT 'Jawa',
  status     ENUM('draf','verifikasi','revisi','inggris','terbit') NOT NULL DEFAULT 'draf',
  catatan    TEXT NULL,                         -- catatan filolog atau AI
  sampul     LONGTEXT NULL,                     -- gambar sampul (alamat file atau data URL); NULL = motif bawaan
  dibuat     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  diubah     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_status (status),
  KEY idx_jenis (jenis)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Satu baris per halaman naskah: aksara, alih aksara, dua terjemahan, dan foto pindaian.
-- Teks yang masih diragukan ditandai [[seperti ini]] dan tampil kuning di situs.
CREATE TABLE halaman (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  naskah_id   BIGINT UNSIGNED NOT NULL,
  nomor       SMALLINT UNSIGNED NOT NULL,       -- 1, 2, 3, ...
  aksara      MEDIUMTEXT NULL,                  -- aksara Jawa (Unicode)
  latin       MEDIUMTEXT NULL,
  indonesia   MEDIUMTEXT NULL,
  inggris     MEDIUMTEXT NULL,
  foto        LONGTEXT NULL,                    -- foto pindaian halaman (alamat file atau data URL)
  PRIMARY KEY (id),
  UNIQUE KEY uq_naskah_nomor (naskah_id, nomor),
  CONSTRAINT fk_halaman_naskah FOREIGN KEY (naskah_id) REFERENCES naskah (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Riwayat revisi: siapa melakukan apa dan kapan
CREATE TABLE riwayat (
  id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  naskah_id  BIGINT UNSIGNED NOT NULL,
  waktu      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  oleh       VARCHAR(100) NULL,
  aksi       TEXT NOT NULL,
  PRIMARY KEY (id),
  KEY idx_riwayat_naskah (naskah_id),
  CONSTRAINT fk_riwayat_naskah FOREIGN KEY (naskah_id) REFERENCES naskah (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------- Data awal: akun contoh ----------
-- PENTING: hash di bawah hanya untuk demo (SHA-256 + garam). Setelah program server
-- ada, ganti dengan hash bcrypt (PHP: password_hash, Node: bcrypt) dan ubah sandinya.
INSERT INTO pengguna (username,nama,sandi_hash,peran) VALUES
 ('petugas','Petugas',SHA2(CONCAT('sonoaksa-demo:','petugas123'),256),'petugas'),
 ('filolog','Filolog',SHA2(CONCAT('sonoaksa-demo:','filolog123'),256),'filolog'),
 ('admin','Admin',SHA2(CONCAT('sonoaksa-demo:','admin123'),256),'admin');

-- ---------- Data awal: naskah contoh ----------
INSERT INTO naskah (id,judul,jenis,abad,bahasa,status,catatan) VALUES (1,'Serat Contoh Piwulang','Serat','19','Jawa','terbit',NULL);
INSERT INTO halaman (naskah_id,nomor,aksara,latin,indonesia,inggris) VALUES
 (1,1,'ꦲꦭꦺꦴꦤ꧀ ꦲꦭꦺꦴꦤ꧀ ꦮꦠꦺꦴꦤ꧀ ꦏꦼꦭꦏꦺꦴꦤ꧀꧉ ꦱꦶꦁ ꦥꦼꦤ꧀ꦠꦶꦁ ꦎꦫ ꦩꦤ꧀ꦝꦼꦒ꧀꧉ ꦮꦺꦴꦁ ꦈꦫꦶꦥ꧀ ꦏꦸꦢꦸ ꦱꦧꦂ ꦭꦤ꧀ ꦠ꧀ꦭꦠꦼꦤ꧀꧉ ꦲꦗ ꦒꦩ꧀ꦥꦁ ꦤꦼꦱꦸ ꦩꦫꦁ ꦭꦶꦪꦤ꧀꧉','Alon-alon waton kelakon. Sing penting ora mandheg. Wong urip kudu sabar lan tlaten. Aja gampang nesu marang liyan.','Pelan-pelan asal terlaksana. Yang penting tidak berhenti. Orang hidup harus sabar dan tekun. Jangan mudah marah kepada orang lain.','Slowly, so long as it gets done. What matters is not to stop. A person must live with patience and diligence. Do not anger easily at others.'),
 (1,2,'ꦱꦥ ꦤꦤ꧀ꦢꦸꦂ꧈ ꦧꦏꦭ꧀ ꦔꦸꦤ꧀ꦢꦸꦃ꧉ ꦱꦥ ꦤꦤ꧀ꦢꦸꦂ ꦏꦧꦺꦕꦶꦏꦤ꧀꧈ ꦧꦏꦭ꧀ ꦔꦸꦤ꧀ꦢꦸꦃ ꦏꦧꦺꦕꦶꦏꦤ꧀꧉ ꦱꦥ ꦤꦤ꧀ꦢꦸꦂ ꦲꦭ꧈ ꦧꦏꦭ꧀ ꦔꦸꦤ꧀ꦢꦸꦃ ꦲꦭ꧉ ꦧꦶꦱ ꦫꦸꦩꦁꦱ ꦆꦏꦸ ꦭꦸꦮꦶꦃ ꦧꦼꦕꦶꦏ꧀ ꦠꦶꦤꦶꦩ꧀ꦧꦁ ꦫꦸꦩꦁꦱ ꦧꦶꦱ꧉','Sapa nandur, bakal ngunduh. Sapa nandur kabécikan, bakal ngunduh kabécikan. Sapa nandur ala, bakal ngunduh ala. Bisa rumangsa iku luwih becik tinimbang rumangsa bisa.','Siapa menanam akan menuai. Siapa menanam kebaikan akan menuai kebaikan. Siapa menanam keburukan akan menuai keburukan. Bisa merasa itu lebih baik daripada merasa bisa.','Whoever plants will harvest. Whoever plants kindness will harvest kindness. Whoever plants evil will harvest evil. Knowing one''s limits is better than thinking one can do everything.'),
 (1,3,'ꦲꦗ ꦢꦸꦩꦺꦃ꧉ ꦈꦫꦶꦥ꧀ ꦆꦏꦸ ꦩꦸꦁ ꦩꦩ꧀ꦥꦶꦂ ꦔꦺꦴꦩ꧀ꦧꦺ꧉ ꦲꦗ ꦱꦺꦴꦩ꧀ꦧꦺꦴꦁ ꦤꦭꦶꦏ ꦭꦒꦶ ꦝꦸꦮꦸꦂ꧉ ꦲꦗ ꦏꦼꦤ꧀ꦝꦠ꧀ ꦤꦭꦶꦏ ꦭꦒꦶ ꦔꦶꦱꦺꦴꦂ꧉','Aja dumèh. Urip iku mung mampir ngombé. Aja sombong nalika lagi dhuwur. Aja kendhat nalika lagi ngisor.','Jangan mentang-mentang. Hidup itu hanya singgah minum. Jangan sombong ketika sedang di atas. Jangan putus asa ketika sedang di bawah.','Do not be arrogant. Life is only a stop for a drink. Do not be proud when you are high. Do not give up when you are low.');
INSERT INTO naskah (id,judul,jenis,abad,bahasa,status,catatan) VALUES (2,'Babad Contoh','Babad','18','Jawa','verifikasi',NULL);
INSERT INTO halaman (naskah_id,nomor,aksara,latin,indonesia,inggris) VALUES
 (2,1,'ꦆꦁ ꦗꦩꦤ꧀ ꦧꦶꦪꦼꦤ꧀ ꦲꦤ ꦏꦫꦗꦤ꧀ ꦒꦼꦝꦺ ꦆꦁ ꦠꦤꦃ ꦗꦮ꧉ ꦫꦗꦤꦺ ꦮꦶꦕꦏ꧀ꦱꦤ ꦭꦤ꧀ ꦢꦶꦏꦱꦶꦲꦶ ꦫꦏꦾꦠꦺ꧉ ꦆꦧꦸ ꦏꦸꦠꦤꦺ ꦲꦤ ꦆꦁ ꦕꦼꦝꦏ꧀ ꦏꦭꦶ ꦒꦼꦝꦺ꧉ ꦱꦮꦃ ꦱꦮꦃ ꦱꦶꦁ ꦱꦸꦧꦸꦂ ꦚꦸꦏꦸꦥꦶ ꦥꦔꦤ꧀ ꦮꦺꦴꦁ ꦱꦏ꧀ ꦤꦼꦒꦫ꧉','Ing jaman biyen ana karajan gedhé ing tanah Jawa. Rajané wicaksana lan dikasihi rakyaté. Ibu kutané ana ing cedhak kali gedhé. Sawah-sawah sing subur nyukupi pangan wong sak negara.','Pada zaman dahulu ada sebuah kerajaan besar di tanah Jawa. Rajanya bijaksana dan dicintai rakyatnya. Ibu kotanya berada di dekat sungai besar. Sawah yang subur mencukupi pangan seluruh negeri.','Long ago there was a great kingdom in the land of Java. Its king was wise and loved by his people. The capital lay near a great river. Fertile rice fields fed the whole country.'),
 (2,2,'ꦫꦗꦤꦺ ꦝꦮꦸꦃ ꦩꦫꦁ ꦥꦫ ꦲꦢꦶꦥꦠꦶ ꦱꦸꦥꦪ ꦤ꧀ꦗꦒ ꦏꦠꦼꦤ꧀ꦠꦽꦩꦤ꧀꧉ ꦱꦧꦼꦤ꧀ ꦲꦢꦶꦥꦠꦶ ꦩꦿꦺꦤ꧀ꦠꦃ ꦆꦁ ꦮꦶꦭꦪꦲꦺ ꦝꦼꦮꦼ ꦝꦼꦮꦼ꧉ ꦈꦥꦼꦠꦶ ꦢꦶꦲꦠꦸꦫꦏꦺ ꦩꦫꦁ ꦏꦫꦠꦺꦴꦤ꧀ ꦱꦧꦼꦤ꧀ ꦠꦲꦸꦤ꧀꧉ ꦪꦺꦤ꧀ ꦲꦤ ꦥꦿꦏꦫ꧈ ꦢꦶꦥꦸꦠꦸꦱ꧀ ꦏꦤ꧀ꦛꦶ ꦲꦢꦶꦭ꧀꧉','Rajané dhawuh marang para adipati supaya njaga katentreman. Saben adipati mréntah ing wilayahé dhewe-dhewe. Upeti diaturaké marang karaton saben taun. Yèn ana prakara, diputus kanthi adil.','Sang raja memerintahkan para [[adipati]] agar menjaga ketenteraman. Setiap [[adipati]] memerintah di wilayahnya masing-masing. Upeti dipersembahkan kepada keraton setiap tahun. Jika ada perkara, diputuskan dengan adil.','The king ordered the [[regents]] to keep the peace. Each [[regent]] ruled in his own region. Tribute was offered to the palace every year. When a dispute arose, it was settled fairly.');
INSERT INTO naskah (id,judul,jenis,abad,bahasa,status,catatan) VALUES (3,'Serat Contoh Tembang','Serat','19','Jawa','terbit',NULL);
INSERT INTO halaman (naskah_id,nomor,aksara,latin,indonesia,inggris) VALUES
 (3,1,'ꦠꦼꦩ꧀ꦧꦁ ꦩꦕꦥꦠ꧀ ꦆꦏꦸ ꦠꦼꦩ꧀ꦧꦁ ꦗꦮ ꦱꦶꦁ ꦔꦁꦒꦺꦴ ꦲꦠꦸꦫꦤ꧀꧉ ꦱꦧꦼꦤ꧀ ꦠꦼꦩ꧀ꦧꦁ ꦢꦸꦮꦺ ꦒꦸꦫꦸ ꦒꦠꦿ꧈ ꦒꦸꦫꦸ ꦮꦶꦭꦔꦤ꧀꧈ ꦭꦤ꧀ ꦒꦸꦫꦸ ꦭꦒꦸ꧉ ꦒꦸꦫꦸ ꦒꦠꦿ ꦪꦲꦶꦏꦸ ꦕꦕꦲꦺ ꦭꦫꦶꦏ꧀ ꦆꦁ ꦱꦧꦼꦤ꧀ ꦥꦢ꧉ ꦒꦸꦫꦸ ꦮꦶꦭꦔꦤ꧀ ꦪꦲꦶꦏꦸ ꦕꦕꦲꦺ ꦮꦤ꧀ꦢ ꦆꦁ ꦱꦧꦼꦤ꧀ ꦭꦫꦶꦏ꧀꧉','Tembang macapat iku tembang Jawa sing nganggo aturan. Saben tembang duwé guru gatra, guru wilangan, lan guru lagu. Guru gatra yaiku cacahé larik ing saben pada. Guru wilangan yaiku cacahé wanda ing saben larik.','Tembang macapat adalah tembang Jawa yang memakai aturan. Setiap tembang memiliki guru gatra, guru wilangan, dan guru lagu. Guru gatra ialah jumlah baris dalam setiap bait. Guru wilangan ialah jumlah suku kata dalam setiap baris.','Macapat is a form of Javanese song that follows set rules. Each song has guru gatra, guru wilangan and guru lagu. Guru gatra is the number of lines in each stanza. Guru wilangan is the number of syllables in each line.'),
 (3,2,'ꦥꦺꦴꦕꦸꦁ ꦭꦤ꧀ ꦩꦶꦗꦶꦭ꧀ ꦆꦏꦸ ꦗꦼꦤꦼꦔꦺ ꦠꦼꦩ꧀ꦧꦁ ꦩꦕꦥꦠ꧀꧉ ꦩꦶꦗꦶꦭ꧀ ꦚꦿꦶꦠꦏꦏꦺ ꦮꦺꦴꦁ ꦱꦶꦁ ꦭꦒꦶ ꦭꦲꦶꦂ ꦆꦁ ꦢꦺꦴꦚ꧉ ꦥꦺꦴꦕꦸꦁ ꦏꦼꦫꦼꦥ꧀ ꦆꦱꦶ ꦒꦸꦪꦺꦴꦤꦤ꧀ ꦭꦤ꧀ ꦠꦼꦏ ꦠꦼꦏꦶ꧉ ꦱꦶꦤꦺꦴꦩ꧀ ꦚꦿꦶꦠꦏꦏꦺ ꦮꦺꦴꦁ ꦲꦼꦤꦺꦴꦩ꧀ ꦱꦶꦁ ꦱꦽꦒꦼꦥ꧀ ꦱꦶꦤꦲꦸ꧉','Pocung lan Mijil iku jenengé tembang macapat. Mijil nyritakaké wong sing lagi lair ing donya. Pocung kerep isi guyonan lan teka-teki. Sinom nyritakaké wong enom sing sregep sinau.','Pocung dan Mijil adalah nama-nama tembang macapat. Mijil menceritakan orang yang baru lahir ke dunia. Pocung sering berisi lelucon dan teka-teki. Sinom menceritakan anak muda yang rajin belajar.','Pocung and Mijil are names of macapat songs. Mijil tells of a person newly born into the world. Pocung often holds jokes and riddles. Sinom tells of a young person who studies diligently.');
INSERT INTO naskah (id,judul,jenis,abad,bahasa,status,catatan) VALUES (4,'Babad Contoh Desa','Babad','18','Jawa','terbit',NULL);
INSERT INTO halaman (naskah_id,nomor,aksara,latin,indonesia,inggris) VALUES
 (4,1,'ꦢꦺꦱ ꦆꦏꦶ ꦢꦶꦮꦶꦮꦶꦠꦶ ꦢꦺꦤꦶꦁ ꦮꦺꦴꦁ ꦮꦺꦴꦁ ꦱꦶꦁ ꦩ꧀ꦧꦧꦠ꧀ ꦲꦭꦱ꧀꧉ ꦝꦶꦱꦶꦏ꧀ ꦥꦥꦤ꧀ ꦏꦸꦮꦶ ꦩꦸꦁ ꦲꦭꦱ꧀ ꦱꦶꦁ ꦱꦼꦥꦶ꧉ ꦮꦺꦴꦁ ꦮꦺꦴꦁ ꦚꦩ꧀ꦧꦸꦠ꧀ ꦒꦮꦼ ꦧꦫꦼꦁ ꦧꦫꦼꦁ ꦔꦤ꧀ꦠꦶ ꦥꦶꦫꦁ ꦥꦶꦫꦁ ꦱꦱꦶ꧉ ꦧꦤ꧀ꦗꦸꦂ ꦢꦶꦧꦔꦸꦤ꧀ ꦎꦩꦃ ꦕꦶꦭꦶꦏ꧀ ꦱꦏ ꦏꦪꦸ ꦭꦤ꧀ ꦮꦸꦭꦸꦃ꧉','Désa iki diwiwiti déning wong-wong sing mbabat alas. Dhisik papan kuwi mung alas sing sepi. Wong-wong nyambut gawe bareng-bareng nganti pirang-pirang sasi. Banjur dibangun omah cilik saka kayu lan wuluh.','Desa ini dimulai oleh orang-orang yang membuka hutan. Dahulu tempat itu hanya hutan yang sepi. Orang-orang bekerja bersama-sama selama beberapa bulan. Lalu dibangun rumah kecil dari kayu dan bambu.','This village was started by people who cleared the forest. At first the place was only a quiet woodland. The people worked together for many months. Then small houses were built of wood and bamboo.'),
 (4,2,'ꦱꦸꦮꦺ ꦱꦸꦮꦺ ꦥꦁꦒꦺꦴꦤꦤ꧀ ꦏꦸꦮꦶ ꦢꦢꦶ ꦥꦥꦤ꧀ ꦱꦶꦁ ꦫꦩꦼ꧉ ꦮꦺꦴꦁ ꦮꦺꦴꦁ ꦱꦏ ꦢꦺꦱ ꦭꦶꦪ ꦩꦼꦭꦸ ꦩꦁꦒꦺꦴꦤ꧀ ꦆꦁ ꦏꦺꦴꦤꦺꦴ꧉ ꦥꦱꦂ ꦢꦶꦧꦸꦏꦏ꧀ ꦱꦧꦼꦤ꧀ ꦥꦶꦠꦸꦁ ꦢꦶꦤ ꦱꦼꦥꦶꦱꦤ꧀꧉ ꦧꦺꦴꦕꦃ ꦧꦺꦴꦕꦃ ꦱꦶꦤꦲꦸ ꦆꦁ ꦔꦶꦱꦺꦴꦂ ꦮꦶꦠ꧀ ꦒꦼꦝꦺ꧉','Suwé-suwé panggonan kuwi dadi papan sing rame. Wong-wong saka désa liya melu manggon ing kono. Pasar dibukak saben pitung dina sepisan. Bocah-bocah sinau ing ngisor wit gedhé.','Lama-kelamaan tempat itu menjadi permukiman yang ramai. Orang-orang dari desa lain ikut menetap di sana. Pasar dibuka tujuh hari sekali. Anak-anak belajar di bawah pohon besar.','In time that place became a lively settlement. People from other villages came to live there. A market opened once every seven days. Children studied beneath a great tree.');
INSERT INTO naskah (id,judul,jenis,abad,bahasa,status,catatan) VALUES (5,'Primbon Contoh Musim','Primbon','20','Jawa','terbit',NULL);
INSERT INTO halaman (naskah_id,nomor,aksara,latin,indonesia,inggris) VALUES
 (5,1,'ꦥꦿꦤꦠ ꦩꦁꦱ ꦪꦲꦶꦏꦸ ꦥꦼꦠꦸꦔꦤ꧀ ꦩꦁꦱ ꦏꦁꦒꦺꦴ ꦮꦺꦴꦁ ꦠꦤꦶ꧉ ꦱꦼꦠꦲꦸꦤ꧀ ꦢꦶꦥꦺꦫꦁ ꦢꦢꦶ ꦫꦺꦴꦭꦱ꧀ ꦩꦁꦱ꧉ ꦱꦧꦼꦤ꧀ ꦩꦁꦱ ꦢꦸꦮꦺ ꦕꦕꦃ ꦢꦶꦤ ꦭꦤ꧀ ꦠꦤ꧀ꦝ ꦲꦭꦩ꧀ ꦝꦼꦮꦼ ꦝꦼꦮꦼ꧉ ꦮꦺꦴꦁ ꦠꦤꦶ ꦚꦮꦁ ꦭꦶꦤ꧀ꦠꦁ ꦭꦤ꧀ ꦲꦔꦶꦤ꧀ ꦏꦁꦒꦺꦴ ꦤꦼꦩ꧀ꦠꦺꦴꦏꦏꦺ ꦮꦼꦏ꧀ꦠꦸ꧉','Pranata mangsa yaiku petungan mangsa kanggo wong tani. Setaun dipérang dadi rolas mangsa. Saben mangsa duwé cacah dina lan tandha alam dhewe-dhewe. Wong tani nyawang lintang lan angin kanggo nemtokaké wektu.','Pranata mangsa adalah perhitungan musim bagi para petani. Setahun dibagi menjadi dua belas mangsa. Setiap mangsa memiliki jumlah hari dan tanda alam sendiri-sendiri. Petani memandang bintang dan angin untuk menentukan waktu.','Pranata mangsa is a seasonal calendar used by farmers. The year is divided into twelve mangsa. Each mangsa has its own number of days and natural signs. Farmers watch the stars and the wind to decide the time.'),
 (5,2,'ꦮꦺꦴꦁ ꦠꦤꦶ ꦩꦶꦮꦶꦠꦶ ꦤꦤ꧀ꦢꦸꦂ ꦤꦭꦶꦏ ꦈꦢꦤ꧀ ꦮꦶꦱ꧀ ꦠꦼꦏ꧉ ꦥꦫꦶ ꦢꦶꦠꦤ꧀ꦢꦸꦂ ꦆꦁ ꦱꦮꦃ ꦱꦶꦁ ꦮꦶꦱ꧀ ꦢꦶꦭꦼꦧꦺꦴꦏꦏꦺ ꦧꦚꦸ꧉ ꦥꦭꦮꦶꦗ ꦢꦶꦠꦤ꧀ꦢꦸꦂ ꦤꦭꦶꦏ ꦩꦁꦱ ꦏꦠꦶꦒ꧉ ꦪꦺꦤ꧀ ꦏꦼꦩꦫꦲꦸ ꦢꦮ꧈ ꦮꦺꦴꦁ ꦠꦤꦶ ꦤꦤ꧀ꦢꦸꦂ ꦱꦶꦁ ꦎꦫ ꦧꦸꦠꦸꦃ ꦲꦏꦺꦃ ꦧꦚꦸ꧉ ꦤꦭꦶꦏ ꦥꦤꦼꦤ꧀꧈ ꦥꦫꦶ ꦢꦶꦗꦸꦥꦸꦏ꧀ ꦏꦤ꧀ꦛꦶ ꦧꦸꦔꦃ꧉ ꦱꦥꦺꦫꦔꦤ꧀ ꦥꦫꦶ ꦢꦶꦱꦶꦩ꧀ꦥꦼꦤ꧀ ꦏꦁꦒꦺꦴ ꦮꦶꦮꦶꦠꦤ꧀ ꦠꦲꦸꦤ꧀ ꦱꦧꦤ꧀ꦗꦸꦫꦺ꧉','Wong tani miwiti nandur nalika udan wis teka. Pari ditandur ing sawah sing wis dilebokaké banyu. Palawija ditandur nalika mangsa katiga. Yèn kemarau dawa, wong tani nandur sing ora butuh akèh banyu. Nalika panen, pari dijupuk kanthi bungah. Sapérangan pari disimpen kanggo wiwitan taun sabanjuré.','Petani mulai menanam ketika hujan sudah tiba. Padi ditanam di sawah yang sudah diairi. Palawija ditanam pada musim kemarau. Jika kemarau panjang, petani menanam yang tidak banyak butuh air. Ketika panen, padi dipetik dengan gembira. Sebagian padi disimpan untuk awal tahun berikutnya.','Farmers begin planting when the rains have arrived. Rice is planted in fields already filled with water. Secondary crops are planted in the dry season. If the dry season is long, farmers plant crops that need little water. At harvest the rice is gathered with joy. Some of the rice is kept for the start of the next year.');
