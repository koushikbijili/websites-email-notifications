# 📌 Website Monitoring Script — README

This project monitors multiple websites, checks if they are **UP or DOWN**, and sends an email report using an HTML template.

---

## ✅ Prerequisites

Before running the script, ensure the following are installed:

### ✔ 1. **SMTP for sending emails**

Install Postfix (recommended):

```bash
sudo apt install postfix mailutils -y
```

Or install sSMTP:

```bash
sudo apt install ssmtp mailutils -y
```

### ✔ 2. Configure SMTP (Gmail Example)

Edit:

```
/etc/ssmtp/ssmtp.conf
```

Add:

```
root=yourgmail@gmail.com
mailhub=smtp.gmail.com:587
rewriteDomain=gmail.com
AuthUser=yourgmail@gmail.com
AuthPass=YOUR_APP_PASSWORD
UseTLS=YES
UseSTARTTLS=YES
hostname=ubuntu
```

🔸 Gmail requires an App Password
[https://myaccount.google.com/apppasswords](https://myaccount.google.com/apppasswords)

---

### ✔ 3. Install curl

```bash
sudo apt install curl -y
```

---

## 📁 Required Files

These files must be present in the same directory:

```
monitor1.sh        → Main script
template.html      → Email HTML structure
websites.txt       → Website list + server names
```

---

## 📄 websites.txt — Required Format

Each line must follow this format:

```
https://website.com=production_server_name
```

### Example:

```
https://google.com=sai
https://github.com=prod1
https://flipkart.com=node5
```

* Website URL on the **left**
* Production server name on the **right**
* Use `=` as separator

If you leave server name empty (example):

```
https://amazon.com=
```

The script will *ask for the name* and then update it automatically.

---

## ▶ How to Run the Script

### Step 1 — Give script execute permission:

```bash
chmod +x monitor1.sh
```

### Step 2 — Run the script:

```bash
./monitor1.sh
```

You will see terminal output:

```
https://google.com is UP — Server: sai
```

Email report will also be sent automatically.

---

## 📌 Notes

* `websites.txt` must not contain duplicates (script removes duplicates automatically).
* Production server names are saved permanently inside `websites.txt`.
* Script works on any Linux system.

---
