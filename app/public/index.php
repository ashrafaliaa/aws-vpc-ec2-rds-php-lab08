<?php
/**
 * Swat Valley Honey & Co. — Live Inventory Viewer
 * Fetches product records in real time from a private Amazon RDS MySQL database.
 */
require '/var/www/config/db.php';

$sql = 'SELECT product_id, product_name, category, price, quantity FROM products ORDER BY product_id';
$result = $conn->query($sql);

if (!$result) {
    error_log('Query failed: ' . $conn->error);
    http_response_code(500);
    exit('Unable to load inventory data.');
}
?>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Honey Inventory | Swat Valley Honey &amp; Co.</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
            margin: 2rem auto;
            max-width: 860px;
            padding: 0 1rem;
            color: #1f2937;
            background-color: #f9fafb;
        }
        h1 {
            margin-bottom: 0.25rem;
            color: #111827;
        }
        h2 {
            margin-top: 0;
            font-weight: 500;
            color: #4b5563;
            font-size: 1.15rem;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 1.25rem;
            background: #ffffff;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.08);
        }
        th, td {
            padding: 0.75rem 1rem;
            border: 1px solid #d1d5db;
            text-align: left;
        }
        th {
            background-color: #1f3864;
            color: #ffffff;
            font-weight: 600;
        }
        tr:nth-child(even) {
            background-color: #f3f4f6;
        }
    </style>
</head>
<body>
    <h1>Swat Valley Honey &amp; Co.</h1>
    <h2>Inventory from Amazon RDS</h2>
    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Product</th>
                <th>Category</th>
                <th>Price (PKR)</th>
                <th>Quantity</th>
            </tr>
        </thead>
        <tbody>
            <?php while ($row = $result->fetch_assoc()): ?>
            <tr>
                <td><?= htmlspecialchars((string)$row['product_id'], ENT_QUOTES, 'UTF-8') ?></td>
                <td><?= htmlspecialchars((string)$row['product_name'], ENT_QUOTES, 'UTF-8') ?></td>
                <td><?= htmlspecialchars((string)($row['category'] ?? ''), ENT_QUOTES, 'UTF-8') ?></td>
                <td><?= htmlspecialchars((string)$row['price'], ENT_QUOTES, 'UTF-8') ?></td>
                <td><?= htmlspecialchars((string)$row['quantity'], ENT_QUOTES, 'UTF-8') ?></td>
            </tr>
            <?php endwhile; ?>
        </tbody>
    </table>
</body>
</html>
<?php $conn->close(); ?>
