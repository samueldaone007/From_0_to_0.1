## What I did today

Created a deploy user gave it a password and added it to the sudo group

```bash
sudo useradd deploy
sudo passwd deploy
sudo usermod -aG sudo deploy
```

# Then install and enable nginx

```bash
sudo apt install nginx
sudo systemctl enable nginx
sudo systemctl start nginx
```

Then straight to creating the html file

```bash
echo <html><body>Random Html file</body></html> | sudo tee /var/www/mysite/index.html
```
and the nginx configuration you would probably find it in /etc/nginx/sites-enabled/
```nginx
server {
    listen 80 default_server;
    server_name _;

    root /var/www/mysite;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

then test and restart if everything is good

```bash
sudo nginx -T
sudo systemctl restart nginx
```
