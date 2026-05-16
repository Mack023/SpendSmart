SpendSmart XAMPP Backend

1. Start Apache and MySQL in XAMPP.
2. Open phpMyAdmin and import [sql/spendsmart.sql](C:\Users\bagsi\Desktop\mobileApp\spendsmart\backend\sql\spendsmart.sql).
3. Copy the folder `backend/api` into your XAMPP `htdocs/spendsmart_api` folder.
4. Your local API URLs will look like:
   - `http://localhost/spendsmart_api/register.php`
   - `http://localhost/spendsmart_api/login.php`
5. If you run the Flutter app on the Android emulator, use `http://10.0.2.2/spendsmart_api`.
6. If you run the app on a real phone, replace `10.0.2.2` with your computer's local IP address, for example `http://192.168.1.5/spendsmart_api`.
