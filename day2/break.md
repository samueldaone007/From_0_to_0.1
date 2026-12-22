## Breaking and fixing configuration

I broke nginx with this script

```bash
#!/bin/bash
conf=/etc/nginx/sites-available/mysite
cp "$conf" /root/mysite.bak

case $((RANDOM % 3)) in
  0) sed -i 's/default_server;/default_server/' "$conf" ;;
  1) chmod 700 /var/www/mysite ;;
  2) rm /etc/nginx/sites-enabled/mysite ;;
esac

systemctl restart nginx >/dev/null 2>&1
echo "Something is broken. Go find it."
```

I tried accesing my page after and og t a 403 first i checked that the configurstion wasnt broken with `systemctl status nginx`.
Nothing was broken on that end so i checked the error logs
```bash
sudo tail /var/log/nginx/error.log
```
I saw it was a permissions issue so i ran

```bash
sudo chmod +r /var/www/hello.html
sudo chmod 755 /var/www/
```
