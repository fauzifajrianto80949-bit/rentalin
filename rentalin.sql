-- RENTALIN : Capstone Basis Data II (STI3124) - MySQL 8 / MariaDB 10.6+
CREATE DATABASE IF NOT EXISTS rentalin;
USE rentalin;

CREATE TABLE merek (
  id_merek INT AUTO_INCREMENT PRIMARY KEY,
  nama_merek VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE jenis_kendaraan (
  id_jenis INT AUTO_INCREMENT PRIMARY KEY,
  nama_jenis VARCHAR(50) NOT NULL UNIQUE,
  kategori ENUM('mobil','motor') NOT NULL DEFAULT 'mobil'
);

CREATE TABLE tarif (
  id_tarif INT AUTO_INCREMENT PRIMARY KEY,
  id_jenis INT NOT NULL,
  tarif_harian DECIMAL(12,2) NOT NULL CHECK (tarif_harian > 0),
  denda_per_jam DECIMAL(12,2) NOT NULL CHECK (denda_per_jam >= 0),
  berlaku_mulai DATE NOT NULL,
  UNIQUE (id_jenis, berlaku_mulai),
  FOREIGN KEY (id_jenis) REFERENCES jenis_kendaraan(id_jenis)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE kendaraan (
  id_kendaraan INT AUTO_INCREMENT PRIMARY KEY,
  id_merek INT NOT NULL,
  id_jenis INT NOT NULL,
  plat_nomor VARCHAR(15) NOT NULL UNIQUE,
  model VARCHAR(50) NOT NULL,
  tahun SMALLINT NOT NULL CHECK (tahun >= 2000),
  km INT NOT NULL DEFAULT 0 CHECK (km >= 0),
  status ENUM('tersedia','disewa','perawatan') NOT NULL DEFAULT 'tersedia',
  FOREIGN KEY (id_merek) REFERENCES merek(id_merek)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_jenis) REFERENCES jenis_kendaraan(id_jenis)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE pelanggan (
  id_pelanggan INT AUTO_INCREMENT PRIMARY KEY,
  nik CHAR(16) NOT NULL UNIQUE,
  nama VARCHAR(100) NOT NULL,
  no_hp VARCHAR(15) NOT NULL,
  alamat VARCHAR(200),
  fax VARCHAR(15)
);

CREATE TABLE sopir (
  id_sopir INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  no_sim VARCHAR(20) NOT NULL UNIQUE,
  biaya_harian DECIMAL(12,2) NOT NULL CHECK (biaya_harian >= 0)
);

CREATE TABLE pemesanan (
  id_pemesanan INT AUTO_INCREMENT PRIMARY KEY,
  id_pelanggan INT NOT NULL,
  tgl_pesan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status ENUM('dipesan','berjalan','selesai','batal') NOT NULL DEFAULT 'dipesan',
  FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE detail_pemesanan (
  id_detail INT AUTO_INCREMENT PRIMARY KEY,
  id_pemesanan INT NOT NULL,
  id_kendaraan INT NOT NULL,
  id_sopir INT NULL,
  tgl_mulai DATETIME NOT NULL,
  tgl_selesai DATETIME NOT NULL,
  harga_harian DECIMAL(12,2) NOT NULL CHECK (harga_harian > 0),
  biaya_sopir_harian DECIMAL(12,2) NOT NULL DEFAULT 0,
  CHECK (tgl_selesai > tgl_mulai),
  FOREIGN KEY (id_pemesanan) REFERENCES pemesanan(id_pemesanan)
    ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (id_kendaraan) REFERENCES kendaraan(id_kendaraan)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_sopir) REFERENCES sopir(id_sopir)
    ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE pembayaran (
  id_pembayaran INT AUTO_INCREMENT PRIMARY KEY,
  id_pemesanan INT NOT NULL,
  tgl_bayar DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  jumlah DECIMAL(12,2) NOT NULL CHECK (jumlah > 0),
  metode ENUM('tunai','transfer','qris') NOT NULL DEFAULT 'tunai',
  FOREIGN KEY (id_pemesanan) REFERENCES pemesanan(id_pemesanan)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE pengembalian (
  id_pengembalian INT AUTO_INCREMENT PRIMARY KEY,
  id_detail INT NOT NULL UNIQUE,
  tgl_kembali DATETIME NOT NULL,
  km_akhir INT NOT NULL CHECK (km_akhir >= 0),
  denda DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (denda >= 0),
  FOREIGN KEY (id_detail) REFERENCES detail_pemesanan(id_detail)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE bengkel (
  id_bengkel INT AUTO_INCREMENT PRIMARY KEY,
  nama_bengkel VARCHAR(100) NOT NULL,
  alamat VARCHAR(200)
);

CREATE TABLE perawatan (
  id_perawatan INT AUTO_INCREMENT PRIMARY KEY,
  id_kendaraan INT NOT NULL,
  id_bengkel INT NULL,
  tgl_masuk DATE NOT NULL,
  tgl_selesai DATE NULL,
  biaya DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (biaya >= 0),
  keterangan VARCHAR(200),
  FOREIGN KEY (id_kendaraan) REFERENCES kendaraan(id_kendaraan)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_bengkel) REFERENCES bengkel(id_bengkel)
    ON UPDATE CASCADE ON DELETE SET NULL
);

-- 3 ALTER terdokumentasi
ALTER TABLE pelanggan ADD COLUMN email VARCHAR(100) UNIQUE;          -- kontak digital
ALTER TABLE kendaraan ADD COLUMN warna VARCHAR(30) DEFAULT 'Hitam';  -- identitas unit
ALTER TABLE bengkel MODIFY COLUMN nama_bengkel VARCHAR(150) NOT NULL; -- nama lebih panjang

-- 1 DROP terdokumentasi: fax tidak dipakai
ALTER TABLE pelanggan DROP COLUMN fax;


-- RENTALIN 02_dml.sql : jalankan pada tabel yang masih kosong
USE rentalin;

INSERT INTO merek (id_merek,nama_merek) VALUES
(1,'Toyota'),
(2,'Daihatsu'),
(3,'Honda'),
(4,'Suzuki'),
(5,'Mitsubishi'),
(6,'Nissan'),
(7,'Mazda'),
(8,'Hyundai'),
(9,'Kia'),
(10,'Wuling'),
(11,'Yamaha'),
(12,'Kawasaki'),
(13,'Isuzu'),
(14,'BMW'),
(15,'Mercedes-Benz'),
(16,'Chery'),
(17,'BYD'),
(18,'Vespa'),
(19,'TVS'),
(20,'Lexus');

INSERT INTO jenis_kendaraan (id_jenis,nama_jenis,kategori) VALUES
(1,'MPV','mobil'),
(2,'SUV','mobil'),
(3,'City Car','mobil'),
(4,'Sedan','mobil'),
(5,'Hatchback','mobil'),
(6,'MPV Premium','mobil'),
(7,'SUV Premium','mobil'),
(8,'Minibus','mobil'),
(9,'Pickup','mobil'),
(10,'Double Cabin','mobil'),
(11,'LCGC','mobil'),
(12,'Mobil Listrik','mobil'),
(13,'Sedan Mewah','mobil'),
(14,'Motor Matic','motor'),
(15,'Motor Bebek','motor'),
(16,'Motor Sport','motor'),
(17,'Skuter Premium','motor'),
(18,'Motor Trail','motor'),
(19,'Motor Listrik','motor'),
(20,'Motor Matic Besar','motor');

INSERT INTO tarif (id_tarif,id_jenis,tarif_harian,denda_per_jam,berlaku_mulai) VALUES
(1,1,350000,35000,'2026-01-01'),
(2,2,500000,50000,'2026-01-01'),
(3,3,300000,30000,'2026-01-01'),
(4,4,450000,45000,'2026-01-01'),
(5,5,325000,32500,'2026-01-01'),
(6,6,900000,90000,'2026-01-01'),
(7,7,1200000,120000,'2026-01-01'),
(8,8,800000,80000,'2026-01-01'),
(9,9,300000,30000,'2026-01-01'),
(10,10,700000,70000,'2026-01-01'),
(11,11,250000,25000,'2026-01-01'),
(12,12,600000,60000,'2026-01-01'),
(13,13,1500000,150000,'2026-01-01'),
(14,14,90000,9000,'2026-01-01'),
(15,15,80000,8000,'2026-01-01'),
(16,16,200000,20000,'2026-01-01'),
(17,17,175000,17500,'2026-01-01'),
(18,18,150000,15000,'2026-01-01'),
(19,19,120000,12000,'2026-01-01'),
(20,20,140000,14000,'2026-01-01');

INSERT INTO kendaraan (id_kendaraan,id_merek,id_jenis,plat_nomor,model,tahun,km) VALUES
(1,1,1,'BM 1037 QA','Avanza',2021,1700),
(2,1,2,'BM 1074 QA','Rush',2022,3400),
(3,2,3,'BM 1111 QA','Ayla',2023,5100),
(4,3,4,'BM 1148 QA','City',2024,6800),
(5,4,5,'BM 1185 QA','Baleno',2025,8500),
(6,1,6,'BM 1222 QA','Alphard',2020,10200),
(7,5,7,'BM 1259 QA','Pajero Sport',2021,11900),
(8,1,8,'BM 1296 QA','Hiace',2022,13600),
(9,4,9,'BM 1333 QA','Carry',2023,15300),
(10,5,10,'BM 1370 QA','Triton',2024,17000),
(11,2,11,'BM 1407 QA','Sigra',2025,18700),
(12,10,12,'BM 1444 QA','Air EV',2020,20400),
(13,14,13,'BM 1481 QA','320i',2021,22100),
(14,3,14,'BM 1518 AB','Beat',2022,23800),
(15,3,15,'BM 1555 AB','Supra X',2023,25500),
(16,11,16,'BM 1592 AB','R15',2024,27200),
(17,18,17,'BM 1629 AB','Primavera',2025,28900),
(18,12,18,'BM 1666 AB','KLX 150',2020,30600),
(19,19,19,'BM 1703 AB','iQube',2021,32300),
(20,11,20,'BM 1740 AB','NMAX',2022,34000);

INSERT INTO pelanggan (id_pelanggan,nik,nama,no_hp,alamat,email) VALUES
(1,'1471000000000001','Andi','081200000001','Pekanbaru','andi@example.com'),
(2,'1471000000000002','Budi','081200000002','Pekanbaru','budi@example.com'),
(3,'1471000000000003','Citra','081200000003','Pekanbaru','citra@example.com'),
(4,'1471000000000004','Dewi','081200000004','Pekanbaru','dewi@example.com'),
(5,'1471000000000005','Eko','081200000005','Pekanbaru','eko@example.com'),
(6,'1471000000000006','Fitri','081200000006','Pekanbaru','fitri@example.com'),
(7,'1471000000000007','Gilang','081200000007','Pekanbaru','gilang@example.com'),
(8,'1471000000000008','Hana','081200000008','Pekanbaru','hana@example.com'),
(9,'1471000000000009','Indra','081200000009','Pekanbaru','indra@example.com'),
(10,'1471000000000010','Joko','081200000010','Pekanbaru','joko@example.com'),
(11,'1471000000000011','Kartika','081200000011','Pekanbaru','kartika@example.com'),
(12,'1471000000000012','Lina','081200000012','Pekanbaru','lina@example.com'),
(13,'1471000000000013','Maya','081200000013','Pekanbaru','maya@example.com'),
(14,'1471000000000014','Nanda','081200000014','Pekanbaru','nanda@example.com'),
(15,'1471000000000015','Oki','081200000015','Pekanbaru','oki@example.com'),
(16,'1471000000000016','Putri','081200000016','Pekanbaru','putri@example.com'),
(17,'1471000000000017','Rahmat','081200000017','Pekanbaru','rahmat@example.com'),
(18,'1471000000000018','Sari','081200000018','Pekanbaru','sari@example.com'),
(19,'1471000000000019','Tono','081200000019','Pekanbaru','tono@example.com'),
(20,'1471000000000020','Wulan','081200000020','Pekanbaru','wulan@example.com');

INSERT INTO sopir (id_sopir,nama,no_sim,biaya_harian) VALUES
(1,'Sopir Andi','SIM00001',150000),
(2,'Sopir Budi','SIM00002',150000),
(3,'Sopir Citra','SIM00003',150000),
(4,'Sopir Dewi','SIM00004',150000),
(5,'Sopir Eko','SIM00005',150000),
(6,'Sopir Fitri','SIM00006',150000),
(7,'Sopir Gilang','SIM00007',150000),
(8,'Sopir Hana','SIM00008',150000),
(9,'Sopir Indra','SIM00009',150000),
(10,'Sopir Joko','SIM00010',150000),
(11,'Sopir Kartika','SIM00011',150000),
(12,'Sopir Lina','SIM00012',150000),
(13,'Sopir Maya','SIM00013',150000),
(14,'Sopir Nanda','SIM00014',150000),
(15,'Sopir Oki','SIM00015',150000),
(16,'Sopir Putri','SIM00016',150000),
(17,'Sopir Rahmat','SIM00017',150000),
(18,'Sopir Sari','SIM00018',150000),
(19,'Sopir Tono','SIM00019',150000),
(20,'Sopir Wulan','SIM00020',150000);

INSERT INTO bengkel (id_bengkel,nama_bengkel,alamat) VALUES
(1,'Bengkel Andi Motor','Pekanbaru'),
(2,'Bengkel Budi Motor','Pekanbaru'),
(3,'Bengkel Citra Motor','Pekanbaru'),
(4,'Bengkel Dewi Motor','Pekanbaru'),
(5,'Bengkel Eko Motor','Pekanbaru'),
(6,'Bengkel Fitri Motor','Pekanbaru'),
(7,'Bengkel Gilang Motor','Pekanbaru'),
(8,'Bengkel Hana Motor','Pekanbaru'),
(9,'Bengkel Indra Motor','Pekanbaru'),
(10,'Bengkel Joko Motor','Pekanbaru'),
(11,'Bengkel Kartika Motor','Pekanbaru'),
(12,'Bengkel Lina Motor','Pekanbaru'),
(13,'Bengkel Maya Motor','Pekanbaru'),
(14,'Bengkel Nanda Motor','Pekanbaru'),
(15,'Bengkel Oki Motor','Pekanbaru'),
(16,'Bengkel Putri Motor','Pekanbaru'),
(17,'Bengkel Rahmat Motor','Pekanbaru'),
(18,'Bengkel Sari Motor','Pekanbaru'),
(19,'Bengkel Tono Motor','Pekanbaru'),
(20,'Bengkel Wulan Motor','Pekanbaru');

INSERT INTO pemesanan (id_pemesanan,id_pelanggan,tgl_pesan,status) VALUES
(1,1,'2026-05-30 08:00:00','selesai'),
(2,2,'2026-06-02 08:00:00','selesai'),
(3,3,'2026-06-05 08:00:00','selesai'),
(4,4,'2026-06-08 08:00:00','selesai'),
(5,5,'2026-06-11 08:00:00','selesai'),
(6,6,'2026-06-14 08:00:00','selesai'),
(7,7,'2026-06-17 08:00:00','selesai'),
(8,8,'2026-06-20 08:00:00','selesai'),
(9,9,'2026-06-23 08:00:00','selesai'),
(10,10,'2026-06-26 08:00:00','selesai'),
(11,11,'2026-06-29 08:00:00','selesai'),
(12,12,'2026-07-02 08:00:00','selesai'),
(13,1,'2026-07-05 08:00:00','selesai'),
(14,2,'2026-07-08 08:00:00','selesai'),
(15,3,'2026-07-11 08:00:00','selesai'),
(16,4,'2026-07-14 08:00:00','selesai'),
(17,5,'2026-07-17 08:00:00','selesai'),
(18,6,'2026-07-20 08:00:00','selesai'),
(19,7,'2026-07-23 08:00:00','selesai'),
(20,8,'2026-07-26 08:00:00','selesai'),
(21,9,'2026-07-29 08:00:00','selesai'),
(22,10,'2026-08-01 08:00:00','selesai'),
(23,11,'2026-08-04 08:00:00','selesai'),
(24,12,'2026-08-07 08:00:00','selesai'),
(25,1,'2026-08-10 08:00:00','selesai'),
(26,2,'2026-08-13 08:00:00','selesai'),
(27,3,'2026-08-16 08:00:00','selesai'),
(28,4,'2026-08-19 08:00:00','selesai'),
(29,5,'2026-08-22 08:00:00','selesai'),
(30,6,'2026-08-25 08:00:00','selesai'),
(31,7,'2026-08-28 08:00:00','selesai'),
(32,8,'2026-08-31 08:00:00','selesai'),
(33,9,'2026-09-03 08:00:00','selesai'),
(34,10,'2026-09-06 08:00:00','selesai'),
(35,11,'2026-09-09 08:00:00','selesai'),
(36,12,'2026-09-12 08:00:00','selesai'),
(37,1,'2026-09-15 08:00:00','selesai'),
(38,2,'2026-09-18 08:00:00','selesai'),
(39,3,'2026-09-21 08:00:00','selesai'),
(40,4,'2026-09-24 08:00:00','selesai'),
(41,5,'2026-09-27 08:00:00','selesai'),
(42,6,'2026-09-30 08:00:00','selesai'),
(43,7,'2026-10-03 08:00:00','selesai'),
(44,8,'2026-10-06 08:00:00','selesai'),
(45,9,'2026-10-09 08:00:00','selesai'),
(46,10,'2026-10-12 08:00:00','selesai'),
(47,11,'2026-10-15 08:00:00','selesai'),
(48,12,'2026-10-18 08:00:00','selesai'),
(49,1,'2026-10-21 08:00:00','selesai'),
(50,2,'2026-10-24 08:00:00','selesai'),
(51,3,'2026-10-27 08:00:00','selesai'),
(52,4,'2026-10-30 08:00:00','selesai'),
(53,5,'2026-11-02 08:00:00','selesai'),
(54,6,'2026-11-05 08:00:00','selesai'),
(55,7,'2026-11-08 08:00:00','selesai'),
(56,8,'2026-12-30 08:00:00','dipesan'),
(57,9,'2027-01-02 08:00:00','dipesan'),
(58,10,'2027-01-05 08:00:00','dipesan'),
(59,11,'2027-01-08 08:00:00','dipesan'),
(60,12,'2027-01-11 08:00:00','dipesan'),
(61,1,'2027-01-14 08:00:00','batal'),
(62,2,'2027-01-17 08:00:00','batal'),
(63,3,'2027-01-20 08:00:00','batal');

INSERT INTO detail_pemesanan (id_detail,id_pemesanan,id_kendaraan,id_sopir,tgl_mulai,tgl_selesai,harga_harian,biaya_sopir_harian) VALUES
(1,1,1,NULL,'2026-06-01 08:00:00','2026-06-03 08:00:00',350000,0),
(2,2,2,NULL,'2026-06-04 08:00:00','2026-06-06 08:00:00',500000,0),
(3,3,3,4,'2026-06-07 08:00:00','2026-06-09 08:00:00',300000,150000),
(4,4,4,NULL,'2026-06-10 08:00:00','2026-06-12 08:00:00',450000,0),
(5,5,5,NULL,'2026-06-13 08:00:00','2026-06-15 08:00:00',325000,0),
(6,6,6,7,'2026-06-16 08:00:00','2026-06-18 08:00:00',900000,150000),
(7,7,7,NULL,'2026-06-19 08:00:00','2026-06-21 08:00:00',1200000,0),
(8,8,8,NULL,'2026-06-22 08:00:00','2026-06-24 08:00:00',800000,0),
(9,9,9,10,'2026-06-25 08:00:00','2026-06-27 08:00:00',300000,150000),
(10,10,10,NULL,'2026-06-28 08:00:00','2026-06-30 08:00:00',700000,0),
(11,11,11,NULL,'2026-07-01 08:00:00','2026-07-03 08:00:00',250000,0),
(12,12,12,13,'2026-07-04 08:00:00','2026-07-06 08:00:00',600000,150000),
(13,13,13,NULL,'2026-07-07 08:00:00','2026-07-09 08:00:00',1500000,0),
(14,14,14,NULL,'2026-07-10 08:00:00','2026-07-12 08:00:00',90000,0),
(15,15,15,NULL,'2026-07-13 08:00:00','2026-07-15 08:00:00',80000,0),
(16,16,16,NULL,'2026-07-16 08:00:00','2026-07-18 08:00:00',200000,0),
(17,17,17,NULL,'2026-07-19 08:00:00','2026-07-21 08:00:00',175000,0),
(18,18,18,NULL,'2026-07-22 08:00:00','2026-07-24 08:00:00',150000,0),
(19,19,19,NULL,'2026-07-25 08:00:00','2026-07-27 08:00:00',120000,0),
(20,20,20,NULL,'2026-07-28 08:00:00','2026-07-30 08:00:00',140000,0),
(21,21,1,2,'2026-07-31 08:00:00','2026-08-02 08:00:00',350000,150000),
(22,22,2,NULL,'2026-08-03 08:00:00','2026-08-05 08:00:00',500000,0),
(23,23,3,NULL,'2026-08-06 08:00:00','2026-08-08 08:00:00',300000,0),
(24,24,4,5,'2026-08-09 08:00:00','2026-08-11 08:00:00',450000,150000),
(25,25,5,NULL,'2026-08-12 08:00:00','2026-08-14 08:00:00',325000,0),
(26,26,6,NULL,'2026-08-15 08:00:00','2026-08-17 08:00:00',900000,0),
(27,27,7,8,'2026-08-18 08:00:00','2026-08-20 08:00:00',1200000,150000),
(28,28,8,NULL,'2026-08-21 08:00:00','2026-08-23 08:00:00',800000,0),
(29,29,9,NULL,'2026-08-24 08:00:00','2026-08-26 08:00:00',300000,0),
(30,30,10,11,'2026-08-27 08:00:00','2026-08-29 08:00:00',700000,150000),
(31,31,11,NULL,'2026-08-30 08:00:00','2026-09-01 08:00:00',250000,0),
(32,32,12,NULL,'2026-09-02 08:00:00','2026-09-04 08:00:00',600000,0),
(33,33,13,14,'2026-09-05 08:00:00','2026-09-07 08:00:00',1500000,150000),
(34,34,14,NULL,'2026-09-08 08:00:00','2026-09-10 08:00:00',90000,0),
(35,35,15,NULL,'2026-09-11 08:00:00','2026-09-13 08:00:00',80000,0),
(36,36,16,NULL,'2026-09-14 08:00:00','2026-09-16 08:00:00',200000,0),
(37,37,17,NULL,'2026-09-17 08:00:00','2026-09-19 08:00:00',175000,0),
(38,38,18,NULL,'2026-09-20 08:00:00','2026-09-22 08:00:00',150000,0),
(39,39,19,NULL,'2026-09-23 08:00:00','2026-09-25 08:00:00',120000,0),
(40,40,20,NULL,'2026-09-26 08:00:00','2026-09-28 08:00:00',140000,0),
(41,41,1,NULL,'2026-09-29 08:00:00','2026-10-01 08:00:00',350000,0),
(42,42,2,3,'2026-10-02 08:00:00','2026-10-04 08:00:00',500000,150000),
(43,43,3,NULL,'2026-10-05 08:00:00','2026-10-07 08:00:00',300000,0),
(44,44,4,NULL,'2026-10-08 08:00:00','2026-10-10 08:00:00',450000,0),
(45,45,5,6,'2026-10-11 08:00:00','2026-10-13 08:00:00',325000,150000),
(46,46,6,NULL,'2026-10-14 08:00:00','2026-10-16 08:00:00',900000,0),
(47,47,7,NULL,'2026-10-17 08:00:00','2026-10-19 08:00:00',1200000,0),
(48,48,8,9,'2026-10-20 08:00:00','2026-10-22 08:00:00',800000,150000),
(49,49,9,NULL,'2026-10-23 08:00:00','2026-10-25 08:00:00',300000,0),
(50,50,10,NULL,'2026-10-26 08:00:00','2026-10-28 08:00:00',700000,0),
(51,51,11,12,'2026-10-29 08:00:00','2026-10-31 08:00:00',250000,150000),
(52,52,12,NULL,'2026-11-01 08:00:00','2026-11-03 08:00:00',600000,0),
(53,53,13,NULL,'2026-11-04 08:00:00','2026-11-06 08:00:00',1500000,0),
(54,54,14,NULL,'2026-11-07 08:00:00','2026-11-09 08:00:00',90000,0),
(55,55,15,NULL,'2026-11-10 08:00:00','2026-11-12 08:00:00',80000,0),
(56,56,16,NULL,'2027-01-01 08:00:00','2027-01-03 08:00:00',200000,0),
(57,57,17,NULL,'2027-01-04 08:00:00','2027-01-06 08:00:00',175000,0),
(58,58,18,NULL,'2027-01-07 08:00:00','2027-01-09 08:00:00',150000,0),
(59,59,19,NULL,'2027-01-10 08:00:00','2027-01-12 08:00:00',120000,0),
(60,60,20,NULL,'2027-01-13 08:00:00','2027-01-15 08:00:00',140000,0),
(61,61,1,NULL,'2027-01-16 08:00:00','2027-01-18 08:00:00',350000,0),
(62,62,2,NULL,'2027-01-19 08:00:00','2027-01-21 08:00:00',500000,0),
(63,63,3,4,'2027-01-22 08:00:00','2027-01-24 08:00:00',300000,150000);

INSERT INTO pembayaran (id_pembayaran,id_pemesanan,tgl_bayar,jumlah,metode) VALUES
(1,1,'2026-06-01 08:00:00',700000,'transfer'),
(2,2,'2026-06-04 08:00:00',1000000,'qris'),
(3,3,'2026-06-07 08:00:00',900000,'tunai'),
(4,4,'2026-06-10 08:00:00',900000,'transfer'),
(5,5,'2026-06-13 08:00:00',650000,'qris'),
(6,6,'2026-06-16 08:00:00',2100000,'tunai'),
(7,7,'2026-06-19 08:00:00',2400000,'transfer'),
(8,8,'2026-06-22 08:00:00',1600000,'qris'),
(9,9,'2026-06-25 08:00:00',900000,'tunai'),
(10,10,'2026-06-28 08:00:00',1400000,'transfer'),
(11,11,'2026-07-01 08:00:00',500000,'qris'),
(12,12,'2026-07-04 08:00:00',1500000,'tunai'),
(13,13,'2026-07-07 08:00:00',3000000,'transfer'),
(14,14,'2026-07-10 08:00:00',180000,'qris'),
(15,15,'2026-07-13 08:00:00',160000,'tunai'),
(16,16,'2026-07-16 08:00:00',400000,'transfer'),
(17,17,'2026-07-19 08:00:00',350000,'qris'),
(18,18,'2026-07-22 08:00:00',300000,'tunai'),
(19,19,'2026-07-25 08:00:00',240000,'transfer'),
(20,20,'2026-07-28 08:00:00',280000,'qris'),
(21,21,'2026-07-31 08:00:00',1000000,'tunai'),
(22,22,'2026-08-03 08:00:00',1000000,'transfer'),
(23,23,'2026-08-06 08:00:00',600000,'qris'),
(24,24,'2026-08-09 08:00:00',1200000,'tunai'),
(25,25,'2026-08-12 08:00:00',650000,'transfer'),
(26,26,'2026-08-15 08:00:00',1800000,'qris'),
(27,27,'2026-08-18 08:00:00',2700000,'tunai'),
(28,28,'2026-08-21 08:00:00',1600000,'transfer'),
(29,29,'2026-08-24 08:00:00',600000,'qris'),
(30,30,'2026-08-27 08:00:00',1700000,'tunai'),
(31,31,'2026-08-30 08:00:00',500000,'transfer'),
(32,32,'2026-09-02 08:00:00',1200000,'qris'),
(33,33,'2026-09-05 08:00:00',3300000,'tunai'),
(34,34,'2026-09-08 08:00:00',180000,'transfer'),
(35,35,'2026-09-11 08:00:00',160000,'qris'),
(36,36,'2026-09-14 08:00:00',400000,'tunai'),
(37,37,'2026-09-17 08:00:00',350000,'transfer'),
(38,38,'2026-09-20 08:00:00',300000,'qris'),
(39,39,'2026-09-23 08:00:00',240000,'tunai'),
(40,40,'2026-09-26 08:00:00',280000,'transfer'),
(41,41,'2026-09-29 08:00:00',700000,'qris'),
(42,42,'2026-10-02 08:00:00',1300000,'tunai'),
(43,43,'2026-10-05 08:00:00',600000,'transfer'),
(44,44,'2026-10-08 08:00:00',900000,'qris'),
(45,45,'2026-10-11 08:00:00',950000,'tunai'),
(46,46,'2026-10-14 08:00:00',1800000,'transfer'),
(47,47,'2026-10-17 08:00:00',2400000,'qris'),
(48,48,'2026-10-20 08:00:00',1900000,'tunai'),
(49,49,'2026-10-23 08:00:00',600000,'transfer'),
(50,50,'2026-10-26 08:00:00',1400000,'qris'),
(51,51,'2026-10-29 08:00:00',800000,'tunai'),
(52,52,'2026-11-01 08:00:00',1200000,'transfer'),
(53,53,'2026-11-04 08:00:00',3000000,'qris'),
(54,54,'2026-11-07 08:00:00',180000,'tunai'),
(55,55,'2026-11-10 08:00:00',160000,'transfer'),
(56,56,'2027-01-01 08:00:00',400000,'qris'),
(57,57,'2027-01-04 08:00:00',350000,'tunai'),
(58,58,'2027-01-07 08:00:00',300000,'transfer'),
(59,59,'2027-01-10 08:00:00',240000,'qris'),
(60,60,'2027-01-13 08:00:00',280000,'tunai');

INSERT INTO pengembalian (id_pengembalian,id_detail,tgl_kembali,km_akhir,denda) VALUES
(1,1,'2026-06-03 08:00:00',1851,0),
(2,2,'2026-06-06 08:00:00',3552,0),
(3,3,'2026-06-09 08:00:00',5253,0),
(4,4,'2026-06-12 08:00:00',6954,0),
(5,5,'2026-06-15 08:00:00',8655,0),
(6,6,'2026-06-18 08:00:00',10356,0),
(7,7,'2026-06-21 08:00:00',12057,0),
(8,8,'2026-06-24 08:00:00',13758,0),
(9,9,'2026-06-27 08:00:00',15459,0),
(10,10,'2026-06-30 10:00:00',17160,140000),
(11,11,'2026-07-03 08:00:00',18861,0),
(12,12,'2026-07-06 08:00:00',20562,0),
(13,13,'2026-07-09 08:00:00',22263,0),
(14,14,'2026-07-12 08:00:00',23964,0),
(15,15,'2026-07-15 08:00:00',25665,0),
(16,16,'2026-07-18 08:00:00',27366,0),
(17,17,'2026-07-21 08:00:00',29067,0),
(18,18,'2026-07-24 08:00:00',30768,0),
(19,19,'2026-07-27 08:00:00',32469,0),
(20,20,'2026-07-30 10:00:00',34170,28000),
(21,21,'2026-08-02 08:00:00',2022,0),
(22,22,'2026-08-05 08:00:00',3724,0),
(23,23,'2026-08-08 08:00:00',5426,0),
(24,24,'2026-08-11 08:00:00',7128,0),
(25,25,'2026-08-14 08:00:00',8830,0),
(26,26,'2026-08-17 08:00:00',10532,0),
(27,27,'2026-08-20 08:00:00',12234,0),
(28,28,'2026-08-23 08:00:00',13936,0),
(29,29,'2026-08-26 08:00:00',15638,0),
(30,30,'2026-08-29 10:00:00',17340,140000),
(31,31,'2026-09-01 08:00:00',19042,0),
(32,32,'2026-09-04 08:00:00',20744,0),
(33,33,'2026-09-07 08:00:00',22446,0),
(34,34,'2026-09-10 08:00:00',24148,0),
(35,35,'2026-09-13 08:00:00',25850,0),
(36,36,'2026-09-16 08:00:00',27552,0),
(37,37,'2026-09-19 08:00:00',29254,0),
(38,38,'2026-09-22 08:00:00',30956,0),
(39,39,'2026-09-25 08:00:00',32658,0),
(40,40,'2026-09-28 10:00:00',34360,28000),
(41,41,'2026-10-01 08:00:00',2213,0),
(42,42,'2026-10-04 08:00:00',3916,0),
(43,43,'2026-10-07 08:00:00',5619,0),
(44,44,'2026-10-10 08:00:00',7322,0),
(45,45,'2026-10-13 08:00:00',9025,0),
(46,46,'2026-10-16 08:00:00',10728,0),
(47,47,'2026-10-19 08:00:00',12431,0),
(48,48,'2026-10-22 08:00:00',14134,0),
(49,49,'2026-10-25 08:00:00',15837,0),
(50,50,'2026-10-28 10:00:00',17540,140000),
(51,51,'2026-10-31 08:00:00',19243,0),
(52,52,'2026-11-03 08:00:00',20946,0),
(53,53,'2026-11-06 08:00:00',22649,0),
(54,54,'2026-11-09 08:00:00',24352,0),
(55,55,'2026-11-12 08:00:00',26055,0);

INSERT INTO perawatan (id_perawatan,id_kendaraan,id_bengkel,tgl_masuk,tgl_selesai,biaya,keterangan) VALUES
(1,1,1,'2026-05-01','2026-05-02',210000,'Servis berkala'),
(2,2,2,'2026-05-02','2026-05-03',220000,'Servis berkala'),
(3,3,3,'2026-05-03','2026-05-04',230000,'Servis berkala'),
(4,4,4,'2026-05-04','2026-05-05',240000,'Servis berkala'),
(5,5,5,'2026-05-05','2026-05-06',250000,'Servis berkala'),
(6,6,6,'2026-05-06','2026-05-07',260000,'Servis berkala'),
(7,7,7,'2026-05-07','2026-05-08',270000,'Servis berkala'),
(8,8,8,'2026-05-08','2026-05-09',280000,'Servis berkala'),
(9,9,9,'2026-05-09','2026-05-10',290000,'Servis berkala'),
(10,10,10,'2026-05-10','2026-05-11',300000,'Servis berkala'),
(11,11,11,'2026-05-11','2026-05-12',310000,'Servis berkala'),
(12,12,12,'2026-05-12','2026-05-13',320000,'Servis berkala'),
(13,13,13,'2026-05-13','2026-05-14',330000,'Servis berkala'),
(14,14,14,'2026-05-14','2026-05-15',340000,'Servis berkala'),
(15,15,15,'2026-05-15','2026-05-16',350000,'Servis berkala'),
(16,16,16,'2026-05-16','2026-05-17',360000,'Servis berkala'),
(17,17,17,'2026-05-17','2026-05-18',370000,'Servis berkala'),
(18,18,18,'2026-05-18','2026-05-19',380000,'Servis berkala'),
(19,19,19,'2026-05-19','2026-05-20',390000,'Servis berkala'),
(20,20,20,'2026-05-20','2026-05-21',400000,'Servis berkala');

-- 5 UPDATE bersyarat
UPDATE kendaraan SET km = 2213 WHERE id_kendaraan = 1 AND km < 2213;  -- km sesuai pengembalian terakhir
UPDATE kendaraan k JOIN (SELECT d.id_kendaraan, MAX(p.km_akhir) AS km FROM pengembalian p JOIN detail_pemesanan d USING (id_detail) GROUP BY d.id_kendaraan) x USING (id_kendaraan) SET k.km = x.km WHERE k.km < x.km;  -- km semua unit
UPDATE tarif SET tarif_harian = tarif_harian * 1.10 WHERE id_jenis IN (6,7);  -- kenaikan kelas premium
UPDATE sopir SET biaya_harian = 175000 WHERE id_sopir <= 5;  -- sopir senior
UPDATE kendaraan SET status = 'perawatan' WHERE id_kendaraan = 9 AND status = 'tersedia';  -- unit masuk servis

-- 3 DELETE bersyarat (detail ikut terhapus lewat ON DELETE CASCADE)
DELETE FROM pemesanan WHERE status = 'batal' AND id_pelanggan = 1;
DELETE FROM pemesanan WHERE status = 'batal' AND id_pelanggan = 2;
DELETE FROM pemesanan WHERE status = 'batal' AND tgl_pesan >= '2027-01-01';


-- RENTALIN 03_dql.sql : 10 kueri SELECT
USE rentalin;

-- 1. DISTINCT: status kendaraan yang ada
SELECT DISTINCT status FROM kendaraan;
-- 2. LIKE: pelanggan yang namanya diawali huruf D atau berakhiran i
SELECT nama, no_hp FROM pelanggan WHERE nama LIKE 'D%' OR nama LIKE '%i';
-- 3. IN: pembayaran nontunai
SELECT id_pembayaran, jumlah, metode FROM pembayaran WHERE metode IN ('transfer','qris');
-- 4. NOT IN: pemesanan yang belum selesai
SELECT id_pemesanan, id_pelanggan, status FROM pemesanan WHERE status NOT IN ('selesai','batal');
-- 5. BETWEEN tanggal: sewa bulan Juli 2026
SELECT id_detail, id_kendaraan, tgl_mulai FROM detail_pemesanan
WHERE tgl_mulai BETWEEN '2026-07-01' AND '2026-07-31 23:59:59';
-- 6. BETWEEN angka: tarif harian 200 ribu sampai 500 ribu
SELECT id_jenis, tarif_harian FROM tarif WHERE tarif_harian BETWEEN 200000 AND 500000;
-- 7. Aritmatika: total biaya tiap detail sewa
SELECT id_detail, DATEDIFF(tgl_selesai, tgl_mulai) AS hari,
       (harga_harian + biaya_sopir_harian) * DATEDIFF(tgl_selesai, tgl_mulai) AS total
FROM detail_pemesanan;
-- 8. Logika AND, OR, NOT
SELECT plat_nomor, model, tahun, km FROM kendaraan
WHERE (tahun >= 2023 OR km < 10000) AND NOT status = 'perawatan';
-- 9. Perbandingan: pengembalian yang kena denda
SELECT id_detail, tgl_kembali, denda FROM pengembalian WHERE denda > 0;
-- 10. Gabungan: mobil/motor tidak sama dengan 'tersedia' atau km >= 30000
SELECT plat_nomor, model, status, km FROM kendaraan WHERE status <> 'tersedia' OR km >= 30000;


-- RENTALIN 04_fungsi.sql : 8 kueri fungsi bawaan
USE rentalin;

-- 1. String
SELECT UPPER(nama) AS nama, CONCAT(no_hp, ' | ', email) AS kontak, LENGTH(nik) AS panjang_nik FROM pelanggan;
-- 2. Numerik
SELECT id_jenis, tarif_harian, ROUND(tarif_harian * 1.11) AS dengan_pajak,
       CEIL(tarif_harian / 24) AS per_jam, MOD(id_jenis, 2) AS sisa_bagi FROM tarif;
-- 3. Tanggal/waktu
SELECT id_detail, DATE_FORMAT(tgl_mulai, '%d-%m-%Y') AS mulai, MONTHNAME(tgl_mulai) AS bulan,
       DATEDIFF(tgl_selesai, tgl_mulai) AS lama_hari FROM detail_pemesanan;
-- 4. Agregat
SELECT COUNT(*) AS transaksi, SUM(jumlah) AS total, AVG(jumlah) AS rata2,
       MIN(jumlah) AS terkecil, MAX(jumlah) AS terbesar FROM pembayaran;
-- 5. GROUP BY + HAVING: pelanggan yang menyewa lebih dari 3 kali
SELECT id_pelanggan, COUNT(*) AS jumlah_sewa FROM pemesanan
GROUP BY id_pelanggan HAVING COUNT(*) > 3 ORDER BY jumlah_sewa DESC;
-- 6. GROUP BY + HAVING: metode bayar dengan total di atas 5 juta
SELECT metode, SUM(jumlah) AS total FROM pembayaran
GROUP BY metode HAVING SUM(jumlah) > 5000000 ORDER BY total DESC;
-- 7. ORDER BY ASC
SELECT plat_nomor, model, km FROM kendaraan ORDER BY km ASC;
-- 8. ORDER BY DESC: pendapatan per bulan
SELECT DATE_FORMAT(tgl_bayar, '%Y-%m') AS bulan, SUM(jumlah) AS pendapatan
FROM pembayaran GROUP BY bulan ORDER BY bulan DESC;


-- RENTALIN 05 : 6 JOIN dan 6 subkueri
USE rentalin;
-- 1. INNER JOIN: kendaraan beserta merek dan jenis
SELECT k.plat_nomor, m.nama_merek, k.model, j.nama_jenis FROM kendaraan k INNER JOIN merek m ON k.id_merek = m.id_merek INNER JOIN jenis_kendaraan j ON k.id_jenis = j.id_jenis;
-- 2. INNER JOIN + agregat: pendapatan per jenis kendaraan
SELECT j.nama_jenis, SUM(b.jumlah) AS pendapatan FROM pembayaran b JOIN detail_pemesanan d ON b.id_pemesanan = d.id_pemesanan JOIN kendaraan k ON d.id_kendaraan = k.id_kendaraan JOIN jenis_kendaraan j ON k.id_jenis = j.id_jenis GROUP BY j.nama_jenis ORDER BY pendapatan DESC;
-- 3. LEFT JOIN: pelanggan yang belum pernah memesan
SELECT p.nama FROM pelanggan p LEFT JOIN pemesanan s ON p.id_pelanggan = s.id_pelanggan WHERE s.id_pemesanan IS NULL;
-- 4. RIGHT JOIN: jumlah tugas tiap sopir
SELECT so.nama, COUNT(d.id_detail) AS jumlah_tugas FROM detail_pemesanan d RIGHT JOIN sopir so ON d.id_sopir = so.id_sopir GROUP BY so.id_sopir, so.nama;
-- 5. SELF JOIN: kendaraan yang sama disewa lagi
SELECT a.id_kendaraan, a.tgl_mulai AS sewa_awal, b.tgl_mulai AS sewa_berikut FROM detail_pemesanan a JOIN detail_pemesanan b ON a.id_kendaraan = b.id_kendaraan AND a.tgl_mulai < b.tgl_mulai;
-- 6. LEFT JOIN + agregat: total sewa tiap kendaraan
SELECT k.model, COUNT(d.id_detail) AS jumlah_sewa FROM kendaraan k LEFT JOIN detail_pemesanan d ON k.id_kendaraan = d.id_kendaraan GROUP BY k.id_kendaraan, k.model ORDER BY jumlah_sewa DESC;
-- 7. Subkueri skalar: pembayaran di atas rata-rata
SELECT id_pembayaran, jumlah FROM pembayaran WHERE jumlah > (SELECT AVG(jumlah) FROM pembayaran);
-- 8. IN: pelanggan yang menyewa lebih dari 3 kali
SELECT nama FROM pelanggan WHERE id_pelanggan IN (SELECT id_pelanggan FROM pemesanan GROUP BY id_pelanggan HAVING COUNT(*) > 3);
-- 9. NOT EXISTS: kendaraan tersedia pada 10-12 Juli 2026
SELECT k.plat_nomor, k.model FROM kendaraan k WHERE k.status <> 'perawatan' AND NOT EXISTS (SELECT 1 FROM detail_pemesanan d JOIN pemesanan s ON d.id_pemesanan = s.id_pemesanan WHERE d.id_kendaraan = k.id_kendaraan AND s.status <> 'batal' AND d.tgl_mulai < '2026-07-12 23:59:59' AND d.tgl_selesai > '2026-07-10 00:00:00');
-- 10. EXISTS: kendaraan yang pernah kena denda
SELECT k.model FROM kendaraan k WHERE EXISTS (SELECT 1 FROM detail_pemesanan d JOIN pengembalian g ON d.id_detail = g.id_detail WHERE d.id_kendaraan = k.id_kendaraan AND g.denda > 0);
-- 11. Korelasi: kendaraan dengan km di atas rata-rata kategorinya
SELECT k.model, k.km, j.kategori FROM kendaraan k JOIN jenis_kendaraan j ON k.id_jenis = j.id_jenis WHERE k.km > (SELECT AVG(k2.km) FROM kendaraan k2 JOIN jenis_kendaraan j2 ON k2.id_jenis = j2.id_jenis WHERE j2.kategori = j.kategori);
-- 12. Korelasi + agregat: total bayar tiap pelanggan
SELECT p.nama, (SELECT SUM(b.jumlah) FROM pembayaran b JOIN pemesanan s ON b.id_pemesanan = s.id_pemesanan WHERE s.id_pelanggan = p.id_pelanggan) AS total_bayar FROM pelanggan p;


-- RENTALIN 06 : 3 VIEW dan 3 INDEX
USE rentalin;
-- VIEW 1
CREATE OR REPLACE VIEW view_kendaraan_tersedia_hari_ini AS SELECT k.id_kendaraan, k.plat_nomor, k.model FROM kendaraan k WHERE k.status = 'tersedia' AND NOT EXISTS (SELECT 1 FROM detail_pemesanan d JOIN pemesanan s ON d.id_pemesanan = s.id_pemesanan WHERE d.id_kendaraan = k.id_kendaraan AND s.status <> 'batal' AND DATE(d.tgl_mulai) <= CURDATE() AND DATE(d.tgl_selesai) >= CURDATE());
SELECT * FROM view_kendaraan_tersedia_hari_ini;
-- VIEW 2
CREATE OR REPLACE VIEW view_jadwal_perawatan AS SELECT r.id_perawatan, k.plat_nomor, k.model, b.nama_bengkel, r.tgl_masuk, r.tgl_selesai FROM perawatan r JOIN kendaraan k ON r.id_kendaraan = k.id_kendaraan LEFT JOIN bengkel b ON r.id_bengkel = b.id_bengkel;
SELECT * FROM view_jadwal_perawatan;
-- VIEW 3 (updatable)
CREATE OR REPLACE VIEW view_data_pelanggan AS SELECT id_pelanggan, nama, no_hp, alamat FROM pelanggan;
SELECT * FROM view_data_pelanggan WHERE id_pelanggan = 1;
UPDATE view_data_pelanggan SET no_hp = '081299999999' WHERE id_pelanggan = 1;
SELECT * FROM view_data_pelanggan WHERE id_pelanggan = 1;
-- INDEX 1
EXPLAIN SELECT id_kendaraan, tgl_mulai, tgl_selesai FROM detail_pemesanan WHERE id_kendaraan = 3 AND tgl_mulai >= '2026-07-01';
CREATE INDEX idx_jadwal_sewa ON detail_pemesanan (id_kendaraan, tgl_mulai, tgl_selesai);
EXPLAIN SELECT id_kendaraan, tgl_mulai, tgl_selesai FROM detail_pemesanan WHERE id_kendaraan = 3 AND tgl_mulai >= '2026-07-01';
-- INDEX 2
EXPLAIN SELECT id_pemesanan, tgl_pesan FROM pemesanan WHERE tgl_pesan >= '2026-10-01' AND tgl_pesan < '2026-10-15';
CREATE INDEX idx_tgl_pesan ON pemesanan (tgl_pesan);
EXPLAIN SELECT id_pemesanan, tgl_pesan FROM pemesanan WHERE tgl_pesan >= '2026-10-01' AND tgl_pesan < '2026-10-15';
-- INDEX 3
EXPLAIN SELECT id_pelanggan, nama FROM pelanggan WHERE nama = 'Budi';
CREATE INDEX idx_nama_pelanggan ON pelanggan (nama);
EXPLAIN SELECT id_pelanggan, nama FROM pelanggan WHERE nama = 'Budi';


-- RENTALIN 07 : 3 stored procedure dan temporary table
USE rentalin;
DROP PROCEDURE IF EXISTS sp_cek_ketersediaan;
DROP PROCEDURE IF EXISTS sp_hitung_biaya_sewa;
DROP PROCEDURE IF EXISTS sp_laporan_utilisasi_armada;
DELIMITER //
CREATE PROCEDURE sp_cek_ketersediaan(IN p_id INT, IN p_mulai DATETIME, IN p_selesai DATETIME, OUT p_tersedia INT)
BEGIN
  IF p_selesai <= p_mulai THEN
    SET p_tersedia = 0;
  ELSE
    SELECT COUNT(*) INTO p_tersedia FROM kendaraan k
    WHERE k.id_kendaraan = p_id AND k.status <> 'perawatan' AND NOT EXISTS (
      SELECT 1 FROM detail_pemesanan d JOIN pemesanan s ON d.id_pemesanan = s.id_pemesanan
      WHERE d.id_kendaraan = p_id AND s.status <> 'batal' AND d.tgl_mulai < p_selesai AND d.tgl_selesai > p_mulai);
  END IF;
END//

CREATE PROCEDURE sp_hitung_biaya_sewa(IN p_id_detail INT, OUT p_total DECIMAL(12,2))
BEGIN
  DECLARE v_hari, v_telat INT DEFAULT 0;
  DECLARE v_harga, v_sopir, v_denda DECIMAL(12,2) DEFAULT 0;
  SELECT GREATEST(CEIL(TIMESTAMPDIFF(HOUR, d.tgl_mulai, d.tgl_selesai) / 24), 1), d.harga_harian, d.biaya_sopir_harian,
         GREATEST(TIMESTAMPDIFF(HOUR, d.tgl_selesai, COALESCE(g.tgl_kembali, d.tgl_selesai)), 0),
         (SELECT t.denda_per_jam FROM tarif t WHERE t.id_jenis = k.id_jenis AND t.berlaku_mulai <= DATE(d.tgl_mulai) ORDER BY t.berlaku_mulai DESC LIMIT 1)
  INTO v_hari, v_harga, v_sopir, v_telat, v_denda
  FROM detail_pemesanan d JOIN kendaraan k ON d.id_kendaraan = k.id_kendaraan
  LEFT JOIN pengembalian g ON d.id_detail = g.id_detail
  WHERE d.id_detail = p_id_detail;
  SET p_total = v_hari * (v_harga + v_sopir) + v_telat * COALESCE(v_denda, 0);
END//

CREATE PROCEDURE sp_laporan_utilisasi_armada(IN p_mulai DATE, IN p_selesai DATE)
BEGIN
  DROP TEMPORARY TABLE IF EXISTS tmp_utilisasi;
  CREATE TEMPORARY TABLE tmp_utilisasi AS
    SELECT k.id_kendaraan, k.model, COUNT(d.id_detail) AS jumlah_sewa,
           COALESCE(SUM(DATEDIFF(d.tgl_selesai, d.tgl_mulai)), 0) AS hari_sewa
    FROM kendaraan k LEFT JOIN detail_pemesanan d ON d.id_kendaraan = k.id_kendaraan
         AND DATE(d.tgl_mulai) BETWEEN p_mulai AND p_selesai
    GROUP BY k.id_kendaraan, k.model;
  SELECT *, CASE WHEN hari_sewa >= 6 THEN 'Tinggi' WHEN hari_sewa > 0 THEN 'Sedang' ELSE 'Menganggur' END AS kategori
  FROM tmp_utilisasi ORDER BY hari_sewa DESC;
END//
DELIMITER ;


-- RENTALIN 08 : 3 trigger (BEFORE dan AFTER)
USE rentalin;
DROP TRIGGER IF EXISTS trg_tolak_bentrok;
DROP TRIGGER IF EXISTS trg_setelah_kembali;
DROP TRIGGER IF EXISTS trg_mulai_perawatan;
DELIMITER //
CREATE TRIGGER trg_tolak_bentrok BEFORE INSERT ON detail_pemesanan FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM detail_pemesanan d JOIN pemesanan s ON d.id_pemesanan = s.id_pemesanan
             WHERE d.id_kendaraan = NEW.id_kendaraan AND s.status <> 'batal'
             AND d.tgl_mulai < NEW.tgl_selesai AND d.tgl_selesai > NEW.tgl_mulai) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jadwal kendaraan bertabrakan';
  END IF;
END//

CREATE TRIGGER trg_setelah_kembali AFTER INSERT ON pengembalian FOR EACH ROW
BEGIN
  UPDATE kendaraan k JOIN detail_pemesanan d ON d.id_kendaraan = k.id_kendaraan
  SET k.status = IF(FLOOR(NEW.km_akhir / 5000) > FLOOR(k.km / 5000), 'perawatan', 'tersedia'),
      k.km = GREATEST(k.km, NEW.km_akhir)
  WHERE d.id_detail = NEW.id_detail;
END//

CREATE TRIGGER trg_mulai_perawatan AFTER INSERT ON perawatan FOR EACH ROW
BEGIN
  IF NEW.tgl_selesai IS NULL THEN
    UPDATE kendaraan SET status = 'perawatan' WHERE id_kendaraan = NEW.id_kendaraan;
  END IF;
END//
DELIMITER ;


-- RENTALIN 09 : transaksi (TCL). Jalankan baris demi baris, bukan dengan SOURCE.
USE rentalin;

-- Skenario 1: pembayaran gagal, kembali ke SAVEPOINT
START TRANSACTION;
INSERT INTO pemesanan (id_pemesanan, id_pelanggan) VALUES (100, 13);
INSERT INTO detail_pemesanan (id_pemesanan, id_kendaraan, tgl_mulai, tgl_selesai, harga_harian) VALUES (100, 3, '2027-02-01 08:00', '2027-02-03 08:00', 300000);
SAVEPOINT sudah_pesan;
INSERT INTO pembayaran (id_pemesanan, jumlah) VALUES (100, -5); -- sengaja gagal (CHECK)
ROLLBACK TO SAVEPOINT sudah_pesan;
INSERT INTO pembayaran (id_pemesanan, jumlah) VALUES (100, 600000);
COMMIT;
SELECT * FROM pembayaran WHERE id_pemesanan = 100;

-- Skenario 2: dua sesi berebut kendaraan 5
-- SESI A
START TRANSACTION;
SELECT * FROM kendaraan WHERE id_kendaraan = 5 FOR UPDATE;
-- SESI B (menunggu sampai A COMMIT)
-- START TRANSACTION;
-- SELECT * FROM kendaraan WHERE id_kendaraan = 5 FOR UPDATE;
-- SESI A
INSERT INTO pemesanan (id_pemesanan, id_pelanggan) VALUES (101, 14);
INSERT INTO detail_pemesanan (id_pemesanan, id_kendaraan, tgl_mulai, tgl_selesai, harga_harian) VALUES (101, 5, '2027-02-10 08:00', '2027-02-12 08:00', 325000);
COMMIT;
-- SESI B (ditolak trigger, lalu dibatalkan)
-- INSERT INTO pemesanan (id_pemesanan, id_pelanggan) VALUES (102, 15);
-- INSERT INTO detail_pemesanan (id_pemesanan, id_kendaraan, tgl_mulai, tgl_selesai, harga_harian) VALUES (102, 5, '2027-02-10 08:00', '2027-02-12 08:00', 325000);
-- ROLLBACK;