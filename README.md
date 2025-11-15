# 📌 Website Monitoring Script — README

This project checks whether websites are **UP or DOWN** and sends an **HTML email report**.
Configuration is simple and file-based so anyone can update it easily.

---

## ✅ Prerequisites

Before running the script, ensure the following packages are installed:

### ✔ 1. Install SMTP (Required for sending emails)

Install Postfix (recommended):

```bash
sudo apt install postfix mailutils -y
```

Or install sSMTP (simple alternative):

```bash
sudo apt install ssmtp mailutils -y
```

### ✔ 2. Configure SMTP (Gmail Example)

Edit the configuration file:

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

🔸 Gmail requires an "App Password":
[https://myaccount.google.com/apppasswords](https://myaccount.google.com/apppasswords)

---

### ✔ 3. Install curl

```bash
sudo apt install curl -y
```

---

## 📁 Required Files

Ensure these three files exist in your project directory:

```
monitor1.sh        → Main script
template.html      → HTML template for email output
websites.txt       → Websites and their production server mapping
```

---

## 📘 websites.txt Format (Important)

Each line must follow this format:

```
https://website.com=production_server_name
```

### Example:

```
https://google.com=sai-server-4
https://github.com=prod-server-1
https://flipkart.com=backend-node-3
```

* Website URL on the **left**
* Production server name on the **right**
* Exactly one `=` symbol as the separator

If you leave the right side empty like this:

```
https://amazon.com=
```

The script will ask:

```
Enter production server name for https://amazon.com:
```

Then automatically update the file.

---

## 📧 Update Email Address in Script (IMPORTANT)

Open `monitor1.sh` and update the email variable:

```bash
TO_EMAIL="youremail@example.com"
```

Replace with your own email ID where reports should be sent.

---

## ▶ How to Run the Script

### Step 1 — Give execution permission:

```bash
chmod +x monitor1.sh
```

### Step 2 — Run the script:

```bash
./monitor1.sh
```

You will see real-time output:

```
https://google.com is UP — Server: sai
https://flipkart.com is DOWN — Server: backend-node-3
```

And you will receive the email report.

---

## 📌 Additional Notes

* Duplicate websites in `websites.txt` are automatically removed.
* Production server names are saved permanently in `websites.txt`.
* Script works on any Linux system (Ubuntu recommended).
* Make sure SMTP is configured correctly, otherwise email will not be sent.

---

