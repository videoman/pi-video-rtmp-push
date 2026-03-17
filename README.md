# This project requires the folling to be installed: 

fim
vlc / cvlc
nginx
libnginx-mod-rtmp


To install them using apt, do the follwoing.
```
apt -y install fim vlc vlc-bin nginx nginx-common libnginx-mod-rtmp
```

Copy the files from the root folder into their respective places. 


enable splashscreen and nginx server.

```
sudo systemctl enable splashscreen
sudo systemctl start splashscreen
sudo systemctl enable nginx
sudo systemctl start nginx
```


