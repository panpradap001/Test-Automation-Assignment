# Q5: Jenkins Pipeline (Robot Framework in Docker)

Jenkins pipeline ที่ดึงโค้ดจาก Git แล้วรัน automated scripts (Robot Framework) ของข้อ 1, 2 และ 3 ภายใน Docker จากนั้นส่งผลเข้า Jenkins

> ข้อ 4 (Mobile) ไม่ได้อยู่ใน pipeline นี้ เพราะต้องใช้ Android Emulator และ Appium Server ส่วนข้อ 6 โจทย์ให้เขียนเป็นฟังก์ชัน Python ไม่ใช่ automated script

## Pipeline (`Jenkinsfile`)

| Stage | ทำอะไร |
|---|---|
| **Checkout Code From Git** | `git` clone `https://github.com/panpradap001/Test-Automation-Assignment.git` (branch `master`) |
| **Run Test Automate** | `docker build` ในโฟลเดอร์ `05_Jenkins_Pipeline` สร้าง image ที่มี Python, Robot Framework, SeleniumLibrary, RequestsLibrary, Chromium (headless) แล้วรัน `robot` ได้ผลออกมาที่ `results/` |
| **Send Result To Jenkins** | Robot Framework plugin (`robot`) แสดง report/log + กราฟ, `junit` จาก `xunit.xml` และ `archiveArtifacts` |

เทสที่ fail จะไม่ทำให้ pipeline หยุดก่อนส่งผล (exit code ของ robot ถูกเก็บไว้ใน `results/robot_rc.txt`) สถานะ build ตัดสินโดย Robot plugin: ผ่าน 100% = เขียว, ≥ 80% = เหลือง, ต่ำกว่านั้น = แดง

## ไฟล์

```
05_Jenkins_Pipeline/
├── Jenkinsfile               # pipeline 3 stage ตามโจทย์
├── testscript/               # case1.robot, case2.robot, case3.robot (สำเนาเทสข้อ 1, 2, 3)
├── Dockerfile                # image สำหรับรันเทส (build context = โฟลเดอร์นี้)
├── robot-ci.args             # ตัวเลือก robot ตอนรันใน CI (Chrome headless)
├── requirements.txt          # Robot Framework + libraries
├── run-local.sh              # รันแบบเดียวกับ Jenkins โดยไม่ต้องมี Jenkins
├── docker-compose.yml        # start Jenkins ในเครื่อง
└── jenkins/                  # Jenkins image + plugins + config (job robot-tests)
```

## วิธีใช้

ต้องมี Docker Desktop

```bash
# รันเทสแบบเดียวกับ Jenkins
cd 05_Jenkins_Pipeline
./run-local.sh

# start Jenkins แล้วเปิด http://localhost:8080 (admin / admin)
docker compose up -d --build
```

ใน Jenkins เปิด job **robot-tests** แล้วกด **Build with Parameters** ดูผลได้ที่เมนู **Robot Results** ของแต่ละ build

### เลือกรันตาม tag

แต่ละไฟล์เทสมี tag ตามข้อ (`Test Tags`): `q1`, `q2`, `q3`

- Jenkins: ใส่ tag ในช่อง **INCLUDE_TAG** (เว้นว่าง = รันทั้งหมด)
- ในเครื่อง: `./run-local.sh q2`

> ครั้งแรกหลังเพิ่ม `parameters` ใน Jenkinsfile ปุ่มจะยังเป็น **Build Now** ให้กด 1 ครั้งก่อน แล้วจะเปลี่ยนเป็น **Build with Parameters**

> ไฟล์ใน `testscript/` เป็นสำเนาจากโฟลเดอร์ข้อ 1, 2, 3 ถ้าแก้เทสต้นฉบับ ให้ก๊อปมาทับที่นี่ด้วย

ถ้าแก้ `Jenkinsfile` ให้ `docker compose restart jenkins` เพื่อให้ job โหลดไฟล์ใหม่
