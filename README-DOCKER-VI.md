# Cai dat Kutt tren Docker Ubuntu (mang noi bo)

Repo: https://github.com/hoangthang0106/kutt

## Cau hinh da chinh trong fork
- Host port: **18900** (container van dung port **3000**, nen mapping la `18900:3000`).
- Dia chi: **http://192.168.20.194:18900**
- Database: SQLite luu ben vung qua Docker named volume `db_data_sqlite`.
- Khong can Redis, PostgreSQL hay MariaDB.
- Lan dau truy cap: tao tai khoan Admin.
- Dang ky cong khai va tao link an danh mac dinh bi tat.
- HTTP mode noi bo (`KUTT_FORCE_HTTP=true`): sinh link `http://`, cho phep cookie dang nhap qua HTTP.

## Cai moi
Chay tren Ubuntu Docker host (khong chay trong Proxmox shell):

```bash
cd ~
git clone https://github.com/hoangthang0106/kutt.git
cd kutt
bash install.sh
```

Script tu tao `.env` voi JWT secret ngau nhien, sau do build va chay.

Neu da clone truoc do:

```bash
cd ~/kutt
git pull origin main
bash install.sh
```

## Kiem tra
```bash
docker compose ps
docker compose logs --tail=80 server
curl http://127.0.0.1:18900/api/health
```

Neu Kutt khoi dong thanh cong, health endpoint tra ve `OK`.

## Doi dia chi IP
Sua dong `KUTT_DOMAIN` trong `.env`, roi chay:
```bash
docker compose up -d
```

## Quan ly
```bash
docker compose restart
docker compose stop
docker compose up -d
```

Khong chay `docker compose down -v` neu muon giu du lieu: `-v` se xoa named volumes.

**Bao mat:** HTTP mode chi dung trong LAN tin cay. Khong mo port 18900 ra Internet khi chua cau hinh HTTPS/TLS. Khi trien khai ten mien HTTPS qua reverse proxy, tat `KUTT_FORCE_HTTP` va can nhac `TRUST_PROXY` phu hop. JWT secret trong `.env` khong duoc commit len GitHub.

**Ghi chu:** Script chi kiem tra port tren server khi chay, khong the xac nhan tinh trang port tu GitHub.
