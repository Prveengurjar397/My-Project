  ~/hackthon-dev/devboard/DEMO_CHEATSHEET.md
# OpsMind AI — Live Presentation & Q&A Commands

## 1. Demo Shuru Karne Se Pehle (Setup Check)
# Terminal 1 (Containers chalu karne ke liye):
cd ~/hackthon-dev/devboard && docker compose up -d

# Terminal 2 (Monitoring Agent chalu karne ke liye - apna token dalein):
export OPSMIND_MONITORING_TOKEN="YAHAN_APNA_TOKEN_PASTE_KAREIN"
python3 ~/hackthon-dev/devboard/monitoring/docker_monitor.py

---

## 2. Live Practical Demo Commands (Judges ke samne chalayein)

### Case A: Database Connection Crash (Payment Service)
docker rm -f opsmind-payment-service 2>/dev/null
docker run --name opsmind-payment-service alpine sh -c "echo 'CRITICAL ERROR: Database connection timeout on port 5432' && exit 1"

### Case B: Memory Full / OOM Crash (Auth Service - agar judge dusra test maange)
docker rm -f opsmind-auth-service 2>/dev/null
docker run --name opsmind-auth-service alpine sh -c "echo 'FATAL ERROR: Out of memory (OOMKilled) in auth-worker' && exit 137"

---

## 3. Judge Question: "Hamari application ke logs ye kaise read karega?"

### Live Proof Command (Judge ko dikhane ke liye ki agent logs kaise padhta hai):
# Jab koi container crash hota hai, agent background me ye command/Docker SDK chalata hai:
docker logs --tail 50 opsmind-payment-service

### Bolne ke liye Answer (3 Simple Points):
1. **No Code Change Needed (Zero-Code Integration):**
   "Sir, aapko apni application ke code me kuch bhi change karne ki zarurat nahi hai. Humara Python Monitoring Agent Docker Socket (`/var/run/docker.sock`) ke zariye Docker Engine se directly juda hota hai."
2. **Source Token + Prefix Matching (`opsmind-*`):**
   "Dashboard par 'Add Source' karke ek Monitoring Token generate hota hai. Jis bhi application container ko monitor karna ho, uske naam ke aage `opsmind-` lagate hain (ya Docker label dete hain)."
3. **Event-Driven Log Collection:**
   "Jaise hi Docker me `die` (crash) event aata hai, agent turant `docker logs --tail 50` se aakhiri 50 lines ke logs uthata hai, local Ollama AI se Root Cause nikalta hai, aur Secure API (`/monitoring/events`) par bhej kar Incident + Task bana deta hai."
