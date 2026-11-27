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
