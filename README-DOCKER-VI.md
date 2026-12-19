# Cai Kutt tu GitHub fork - Ubuntu Docker / Portainer

Fork: https://github.com/hoangthang0106/kutt

## Thong so mac dinh
- Port: **18900** tren host, **3000** trong container.
- LAN: **http://192.168.20.194:18900**.
- SQLite + volume Docker `kutt_db_data_sqlite` (Compose ten project la kutt).
- Khong can Redis hay Postgres.
- Tu tao JWT secret ngau nhien trong data volume (`/var/lib/kutt/jwt_secret`), khong phai dat password/JWT tren GitHub.
- Lan dau vao web: tao tai khoan Admin.
- Mac dinh tat dang ky cong khai va tao link an danh.

## Cach 1 - Portainer: Git repository
Trong Portainer, chon **Stacks > Add stack > Git Repository**:
- Name: `kutt`
- Repository URL: `https://github.com/hoangthang0106/kutt`
- Repository reference: `refs/heads/main` (hoac `main` theo phien ban Portainer)
- Compose path: `docker-compose.yml`
- Deploy the stack

Khong can dung `install.sh` trong Portainer. JWT duoc tao khi container khoi dong.
Luu y: mot so phien ban/trien khai Portainer CE, dac biet agent/remote host, co the bi loi build tu `build: .` trong Git stack. Neu gap loi `build context`/Dockerfile thi dung cach 2.

## Cach 2 - SSH Ubuntu
```bash
cd ~
git clone https://github.com/hoangthang0106/kutt.git
cd kutt
bash install.sh
```

Neu da clone:
```bash
cd ~/kutt
git pull origin main
bash install.sh
```

## Doi ten hien thi hoac ten mien
Cac bien co the nhap trong Portainer (Environment variables) hoac file .env (khi cai bang lenh):

| Bien | Mac dinh | Vi du |
| --- | --- | --- |
| `KUTT_SITE_NAME` | Kutt | PT Short Links |
| `KUTT_DOMAIN` | 192.168.20.194:18900 | go.example.com |
| `KUTT_FORCE_HTTP` | true | false (khi co HTTPS) |
| `KUTT_TRUST_PROXY` | false | true (chi khi sau proxy tin cay, khong truy cap truc tiep) |

Khi dua ra Internet phai co domain, TLS/HTTPS qua Cloudflare Tunnel hoac reverse proxy.
Khi dung domain HTTPS, dat `KUTT_DOMAIN=go.example.com` va `KUTT_FORCE_HTTP=false`.
Voi Cloudflare Tunnel, map hostname `go.example.com` den origin `http://192.168.20.194:18900`.
Khong port-forward 18900 truc tiep tu router; tat auto deploy update tru khi da kiem tra commit.

## Kiem tra va sao luu
```bash
docker compose ps
docker compose logs --tail=80 server
curl http://127.0.0.1:18900/api/health
```
SQL database va JWT key nam chung trong named volume. Sao luu volume theo chu ky.
Khong chay `docker compose down -v` neu muon giu du lieu.

**Bao mat:** HTTP chi de thu nghiem trong LAN tin cay; khi dua ra Internet bat buoc HTTPS.
Khong tu nhan repo an toan tuyet doi; cap nhat Portainer va kiem tra npm audit, dependency.
