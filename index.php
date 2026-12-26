<?php
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
$db = new mysqli("localhost", "root", "", "rentalin"); // isi password jika ada

$pesan = "";
if ($_SERVER["REQUEST_METHOD"] === "POST") {
    if ($_POST["aksi"] === "cek") {
        $id = (int) $_POST["id"];
        $mulai = str_replace("T", " ", $_POST["mulai"]);
        $selesai = str_replace("T", " ", $_POST["selesai"]);
        $s = $db->prepare("CALL sp_cek_ketersediaan(?, ?, ?, @ada)");
        $s->bind_param("iss", $id, $mulai, $selesai);
        $s->execute();
        $ada = $db->query("SELECT @ada AS ada")->fetch_assoc()["ada"];
        $pesan = $ada ? "Kendaraan tersedia" : "Kendaraan tidak tersedia";
    } else {
        $detail = (int) $_POST["detail"];
        $s = $db->prepare("CALL sp_hitung_biaya_sewa(?, @total)");
        $s->bind_param("i", $detail);
        $s->execute();
        $total = $db->query("SELECT @total AS total")->fetch_assoc()["total"];
        $pesan = $total === null ? "Detail tidak ditemukan" : "Total biaya: Rp" . number_format($total, 0, ",", ".");
    }
}

$cari = "%" . ($_GET["cari"] ?? "") . "%";
$s = $db->prepare("SELECT id_kendaraan, plat_nomor, model, status FROM kendaraan WHERE model LIKE ? ORDER BY id_kendaraan");
$s->bind_param("s", $cari);
$s->execute();
$daftar = $s->get_result()->fetch_all(MYSQLI_ASSOC);
?>
<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<title>RENTALIN</title>
<style>body{font-family:sans-serif;max-width:700px;margin:auto;padding:16px}table{border-collapse:collapse;width:100%}td,th{border:1px solid #999;padding:6px}input,button{margin:4px;padding:4px}</style>
</head>
<body>
<h1>RENTALIN</h1>
<p><b><?= htmlspecialchars($pesan) ?></b></p>

<h3>Cek ketersediaan</h3>
<form method="post">
  <input type="hidden" name="aksi" value="cek">
  <input type="number" name="id" placeholder="ID kendaraan" required>
  <input type="datetime-local" name="mulai" required>
  <input type="datetime-local" name="selesai" required>
  <button>Cek</button>
</form>

<h3>Hitung biaya sewa</h3>
<form method="post">
  <input type="hidden" name="aksi" value="biaya">
  <input type="number" name="detail" placeholder="ID detail" required>
  <button>Hitung</button>
</form>

<h3>Daftar kendaraan</h3>
<form><input name="cari" placeholder="Cari model"><button>Cari</button></form>
<table>
<tr><th>ID</th><th>Plat</th><th>Model</th><th>Status</th></tr>
<?php foreach ($daftar as $k): ?>
<tr><?php foreach ($k as $v): ?><td><?= htmlspecialchars($v) ?></td><?php endforeach; ?></tr>
<?php endforeach; ?>
</table>
</body>
</html>