#!/bin/bash
set -e

DB_NAME="toko_laptop"
DB_USER="admin_laptop"
DB_PASS="TokoLaptop123!"
WEB_DIR="/var/www/html/toko-laptop"

echo "=== [1/6] Update daftar paket & pasang utilitas dasar ==="
apt update
apt install -y openssh-server openssh-sftp-server wget curl unzip nano

echo "=== [2/6] Konfigurasi SSH agar root bisa login via WinSCP/SSH ==="
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
/etc/init.d/ssh restart || systemctl restart ssh

echo "=== [3/6] Install Apache2 & PHP ==="
apt install -y apache2 php libapache2-mod-php php-mysql php-mbstring php-xml php-curl
systemctl enable apache2
systemctl restart apache2

echo "=== [4/6] Install & jalankan MariaDB ==="
apt install -y mariadb-server
systemctl enable mariadb
systemctl start mariadb

echo "=== [5/6] Buat database, user, dan tabel produk laptop ==="
mariadb -u root <<EOF
CREATE DATABASE IF NOT EXISTS TOKO_LAPTOP;
CREATE USER IF NOT EXISTS 'J-COMP'@'localhost' IDENTIFIED BY '123';
GRANT ALL PRIVILEGES ON TOKO_LAPTOP.* TO 'J-COMP'@'localhost';
FLUSH PRIVILEGES;

USE TOKO_LAPTOP;
CREATE TABLE IF NOT EXISTS produk_laptop (
    id INT AUTO_INCREMENT PRIMARY KEY,
    merek VARCHAR(60) NOT NULL,
    nama_model VARCHAR(120) NOT NULL,
    prosesor VARCHAR(80),
    ram VARCHAR(40),
    penyimpanan VARCHAR(60),
    harga INT NOT NULL,
    stok INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO produk_laptop (merek, nama_model, prosesor, ram, penyimpanan, harga, stok)
SELECT 'ASUS', 'VivoBook 14', 'AMD Ryzen 5', '8GB DDR4', '512GB SSD', 7499000, 5
WHERE NOT EXISTS (SELECT 1 FROM produk_laptop);
EOF

echo "=== [6/6] Siapkan folder web & file koneksi PHP ==="
rm -f /var/www/html/index.html
mkdir -p "${WEB_DIR}"

cat <<EOF > "${WEB_DIR}/koneksi.php"
<?php
\$host = "localhost";
\$user = "${DB_USER}";
\$pass = "${DB_PASS}";
\$db   = "${DB_NAME}";

\$koneksi = mysqli_connect(\$host, \$user, \$pass, \$db);

if (!\$koneksi) {
    die("Koneksi database gagal: " . mysqli_connect_error());
}
?>
EOF

cat <<'EOF' > "${WEB_DIR}/index.php"
<?php
require 'koneksi.php';

$query = "SELECT id, merek, nama_model, prosesor, ram, penyimpanan, harga, stok FROM produk_laptop ORDER BY id DESC";
$hasil = mysqli_query($koneksi, $query);
?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>Toko Laptop</title>
</head>
<body>
  <h1>Katalog Toko Laptop</h1>
  <table border="1" cellpadding="8" cellspacing="0">
    <tr>
      <th>No</th>
      <th>Merek</th>
      <th>Model</th>
      <th>Prosesor</th>
      <th>RAM</th>
      <th>Penyimpanan</th>
      <th>Harga</th>
      <th>Stok</th>
    </tr>
    <?php $no = 1; while ($row = mysqli_fetch_assoc($hasil)) : ?>
    <tr>
      <td><?= $no++; ?></td>
      <td><?= htmlspecialchars($row['merek']); ?></td>
      <td><?= htmlspecialchars($row['nama_model']); ?></td>
      <td><?= htmlspecialchars($row['prosesor']); ?></td>
      <td><?= htmlspecialchars($row['ram']); ?></td>
      <td><?= htmlspecialchars($row['penyimpanan']); ?></td>
      <td>Rp <?= number_format($row['harga'], 0, ',', '.'); ?></td>
      <td><?= (int) $row['stok']; ?></td>
    </tr>
    <?php endwhile; ?>
  </table>
</body>
</html>
EOF

chown -R www-data:www-data "${WEB_DIR}"
chmod -R 755 "${WEB_DIR}"

echo "=== Selesai! Status layanan ==="
systemctl status ssh --no-pager || service ssh status
systemctl status apache2 --no-pager
systemctl status mariadb --no-pager
echo "IP Server:"
ip -4 addr show | grep inet
<?php $currentPage = basename($_SERVER['PHP_SELF']); ?>
<aside class="lg:col-span-3 space-y-5">

    <!-- Menu File Explorer -->
    <div class="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
        <div class="px-4 py-3 bg-slate-50 border-b border-slate-200 flex items-center justify-between">
            <span class="text-xs font-bold uppercase tracking-wider text-slate-600 flex items-center gap-2">
                <i class="fa-solid fa-code text-blue-600"></i> File Explorer Toko
            </span>
            <span class="text-[11px] font-semibold bg-slate-200 text-slate-600 px-2 py-0.5 rounded">PHP Modular</span>
        </div>
        <nav class="p-2 space-y-1 text-sm">
            <a href="index.php" class="w-full flex items-center justify-between px-3 py-2.5 rounded-xl transition <?php echo $currentPage == 'index.php' ? 'font-semibold bg-blue-50 text-blue-700 border-l-4 border-blue-600' : 'font-medium text-slate-600 hover:bg-slate-50'; ?>">
                <span class="flex items-center gap-2.5"><i class="fa-brands fa-php text-blue-600 text-base"></i> index.php</span>
                <span class="text-xs <?php echo $currentPage == 'index.php' ? 'text-blue-500' : 'text-slate-400'; ?>">Katalog</span>
            </a>
            <a href="home.php" class="w-full flex items-center justify-between px-3 py-2.5 rounded-xl transition <?php echo $currentPage == 'home.php' ? 'font-semibold bg-blue-50 text-blue-700 border-l-4 border-blue-600' : 'font-medium text-slate-600 hover:bg-slate-50'; ?>">
                <span class="flex items-center gap-2.5"><i class="fa-brands fa-php text-indigo-500 text-base"></i> home.php</span>
                <span class="text-xs <?php echo $currentPage == 'home.php' ? 'text-blue-500' : 'text-slate-400'; ?>">Beranda</span>
            </a>
            <a href="kontak.php" class="w-full flex items-center justify-between px-3 py-2.5 rounded-xl transition <?php echo $currentPage == 'kontak.php' ? 'font-semibold bg-blue-50 text-blue-700 border-l-4 border-blue-600' : 'font-medium text-slate-600 hover:bg-slate-50'; ?>">
                <span class="flex items-center gap-2.5"><i class="fa-brands fa-php text-emerald-600 text-base"></i> kontak.php</span>
                <span class="text-xs <?php echo $currentPage == 'kontak.php' ? 'text-blue-500' : 'text-slate-400'; ?>">Lokasi/WA</span>
            </a>
            <a href="garansi.php" class="w-full flex items-center justify-between px-3 py-2.5 rounded-xl transition <?php echo $currentPage == 'garansi.php' ? 'font-semibold bg-blue-50 text-blue-700 border-l-4 border-blue-600' : 'font-medium text-slate-600 hover:bg-slate-50'; ?>">
                <span class="flex items-center gap-2.5"><i class="fa-brands fa-php text-amber-600 text-base"></i> garansi.php</span>
                <span class="text-xs <?php echo $currentPage == 'garansi.php' ? 'text-blue-500' : 'text-slate-400'; ?>">Ketentuan</span>
            </a>
            <a href="images.css" target="_blank" class="w-full flex items-center justify-between px-3 py-2.5 rounded-xl font-medium text-slate-600 hover:bg-slate-50 transition">
                <span class="flex items-center gap-2.5"><i class="fa-brands fa-css3-alt text-sky-500 text-base"></i> images.css</span>
                <span class="text-xs text-slate-400">Lihat CSS</span>
            </a>
        </nav>
    </div>

    <?php if ($currentPage == 'index.php'): ?>
    <!-- Filter Spesifikasi (Khusus Halaman Katalog) -->
    <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-4 space-y-4">
        <div class="flex items-center justify-between border-b border-slate-100 pb-3">
            <h2 class="font-bold text-slate-800 text-sm flex items-center gap-2">
                <i class="fa-solid fa-sliders text-blue-600"></i> Filter Spesifikasi
            </h2>
            <button onclick="resetFilters()" class="text-xs font-semibold text-blue-600 hover:underline">Reset</button>
        </div>

        <div>
            <label class="block text-[11px] font-bold uppercase tracking-wider text-slate-500 mb-1.5">Merk Laptop</label>
            <select id="brandFilter" onchange="applyFilters()" class="w-full bg-slate-50 border border-slate-200 rounded-xl px-3 py-2 text-sm focus:border-blue-500 outline-none">
                <option value="ALL">Semua Merk</option>
                <option value="ASUS">ASUS</option>
                <option value="Lenovo">Lenovo</option>
                <option value="Acer">Acer</option>
                <option value="HP">HP</option>
                <option value="Apple">Apple MacBook</option>
                <option value="MSI">MSI</option>
            </select>
        </div>

        <div>
            <label class="block text-[11px] font-bold uppercase tracking-wider text-slate-500 mb-1.5">Kategori Penggunaan</label>
            <select id="categoryFilter" onchange="applyFilters()" class="w-full bg-slate-50 border border-slate-200 rounded-xl px-3 py-2 text-sm focus:border-blue-500 outline-none">
                <option value="ALL">Semua Kategori</option>
                <option value="Gaming">Gaming & Rendering</option>
                <option value="Ultrabook">Ultrabook / Bisnis</option>
                <option value="Pelajar">Pelajar & Kantor</option>
            </select>
        </div>

        <div>
            <label class="block text-[11px] font-bold uppercase tracking-wider text-slate-500 mb-2">Kondisi Unit</label>
            <div class="space-y-2 text-sm">
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="radio" name="conditionFilter" value="ALL" checked onchange="applyFilters()" class="text-blue-600">
                    <span>Semua Kondisi</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="radio" name="conditionFilter" value="Baru" onchange="applyFilters()" class="text-blue-600">
                    <span class="bg-emerald-100 text-emerald-700 text-xs font-semibold px-2 py-0.5 rounded">Baru</span>
                    <span class="text-xs text-slate-600">BNIB Box Segel</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="radio" name="conditionFilter" value="Bekas" onchange="applyFilters()" class="text-blue-600">
                    <span class="bg-amber-100 text-amber-700 text-xs font-semibold px-2 py-0.5 rounded">Bekas</span>
                    <span class="text-xs text-slate-600">Second Mulus</span>
                </label>
            </div>
        </div>

        <div>
            <div class="flex justify-between items-center mb-1">
                <label class="text-[11px] font-bold uppercase tracking-wider text-slate-500">Maksimal Harga</label>
                <span id="priceLabel" class="text-xs font-bold text-blue-600">Rp 25 Juta</span>
            </div>
            <input type="range" id="priceRange" min="3000000" max="25000000" step="500000" value="25000000" oninput="updatePriceLabel()" class="w-full accent-blue-600 cursor-pointer">
            <div class="flex justify-between text-[11px] text-slate-400 mt-1">
                <span>Rp 3 Juta</span>
                <span>Rp 25 Juta</span>
            </div>
        </div>
    </div>
    <?php endif; ?>

    <!-- Info Jam Buka -->
    <div class="bg-slate-900 text-white rounded-2xl p-4 shadow-md space-y-2.5">
        <div class="flex items-center gap-2 font-bold text-sm text-blue-400">
            <i class="fa-solid fa-store"></i> J-COMP Karangampel
        </div>
        <p class="text-xs text-slate-300 leading-relaxed">
            Melayani Jual-Beli, Tukar Tambah, Servis Laptop & Sparepart di Indramayu.
        </p>
        <div class="pt-2 border-t border-slate-800 text-xs flex justify-between">
            <span class="text-slate-400">Jam Buka:</span>
            <span class="font-semibold text-emerald-400">09.00 - 17.00 WIB</span>
        </div>
    </div>
</aside>
