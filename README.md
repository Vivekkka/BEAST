# 🐉 BEAST – Scope-Safe Recon Engine

> **NO LIMITS • NO MERCY • JUST RECON**

**BEAST** is a cinematic, scope-safe subdomain reconnaissance tool built for  
**bug bounty hunters** and **security researchers**.

It focuses on producing **clean, in-scope results only**, preventing  
out-of-scope noise commonly returned by third-party recon sources.

---

## ✨ Features

- 🎬 Cinematic loading & boot animation  
- 🔒 **Strict scope-safe filtering**  
  - Only `target.com` and `*.target.com`  
- ⚡ Real execution (no fake progress bars)  
- 🧰 Multiple subdomain enumeration tools  
- ⏱ Amass with 15-minute timeout  
- 📂 Organized results per target  
- 🛑 Ctrl+C safe exit  
- 💀 Bug bounty ready  

---

## 🧰 Tools Used

### Local Tools
- subfinder  
- amass  
- assetfinder  
- findomain  
- chaos  
- github-subdomains  
- knockpy  
- sudomy  
- httpx  

### Third-Party Sources
- crt.sh  
- CertSpotter  
- BufferOver  
- HackerTarget  
- RapidDNS  
- Anubis  
- ThreatCrowd  

> ⚠️ Third-party sources may return noisy data.  
> BEAST applies a **final strict scope filter** to ensure safety.

---

## 📦 Installation

### Clone the Repository
```bash
git clone https://github.com/vivekkk_a/BEAST.git
cd BEAST
```

### Make the Script Executable
```bash
chmod +x beast.sh
```

---

## ▶ Usage

Run BEAST from the project directory:

```bash
./beast.sh
```

### Example Run
```text
BEAST IS LOADING
NO LIMITS • NO MERCY • JUST RECON
LET THE BEAST START
Enter Target Domain → example.com
```

---

## ⚠ Disclaimer

This tool is intended **only for authorized security testing**.

Do NOT scan domains you do not own or do not have permission to test.  
The author is not responsible for misuse.

---

## 👤 Author

**Vivek Kumar Digar (vivekkk_a)**  
Bug Bounty Hunter • Security Researcher • Recon Automation

---

## ⭐ Support

If you find this tool useful:
- ⭐ Star the repository  
- 🐞 Report issues  
- 💡 Suggest improvements  

Happy Hunting ☠️

