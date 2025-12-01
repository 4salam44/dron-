# 🚁 Drone Simulator - محاكي الدرون الشامل

## 📋 نظرة عامة

**محاكي الدرون** هو نظام شامل لمحاكاة طائرات الدرون في بيئة افتراضية واقعية. يوفر المحاكي تجربة تعلم آمنة وتفاعلية لتطوير مهارات التشغيل وبرمجة الدرونات.

### 🌟 المزايا الرئيسية

- **🎯 محاكاة فيزيائية دقيقة** باستخدام Gazebo
- **🧠 نظام تحكم متقدم** مع ROS 2 Humble
- **👁️ رؤية حاسوبية متطورة** مع YOLO v8 وتتبع الأهداف
- **🛡️ أمان وواقعية عالية** في المحاكاة
- **🎮 سهولة في الاستخدام** مع أدوات إدارة بسيطة
- **🌐 واجهة ويب تفاعلية** للمراقبة والتحكم

---

## 🚀 التثبيت السريع

### الطريقة السريعة (المستحسنة):
```bash
# 1. تحميل الحزمة
curl -sSL https://github.com/your-repo/drone-simulator/archive/main.zip
unzip main.zip && cd drone-simulator-main

# 2. تشغيل الإعداد السريع
chmod +x setup.sh
./setup.sh

# 3. اختيار تثبيت شامل
# اختر الخيار 1 للتثبيت الكامل
```

### أوامر التثبيت المتقدمة:
```bash
# فحص النظام أولاً
chmod +x check-system.sh
./check-system.sh

# تشغيل المثبت
chmod +x install-drone-sim.sh
./install-drone-sim.sh

# إعادة تحميل البيئة
source ~/.bashrc

# اختبار التثبيت
drone-sim test
```

---

## 📦 محتويات الحزمة

### 📁 ملفات التثبيت:
- `install-drone-sim.sh` - المثبت الرئيسي الشامل
- `check-system.sh` - فحص النظام والتطلبات
- `setup.sh` - الإعداد السريع التفاعلي
- `drone-sim-config.yaml` - ملف التكوين الشامل

### 📁 ملفات الإدارة:
- `scripts/drone-sim-v2.sh` - أداة إدارة متقدمة
- `web/dashboard.html` - واجهة ويب تفاعلية
- `web/server.py` - خادم الويب المحلي
- `web/run-server.sh` - مشغل الخادم

### 📁 الوثائق:
- `docs/USER_GUIDE.md` - دليل المستخدم الشامل
- `README.md` - هذا الملف

---

## 🎮 الاستخدام

### أوامر CLI الأساسية:
```bash
# بدء تشغيل المحاكي
drone-sim start

# إيقاف المحاكي
drone-sim stop

# إعادة تشغيل
drone-sim restart

# فحص حالة المحاكي
drone-sim status

# اختبار النظام
drone-sim test

# عرض السجلات
drone-sim logs
```

### أوامر CLI المتقدمة (v2):
```bash
# استخدام الأداة المتقدمة
chmod +x scripts/drone-sim-v2.sh
./scripts/drone-sim-v2.sh start

# إدارة النسخ الاحتياطية
./scripts/drone-sim-v2.sh backup
./scripts/drone-sim-v2.sh restore

# تنظيف النظام
./scripts/drone-sim-v2.sh clean

# فتح واجهة الويب
./scripts/drone-sim-v2.sh web
```

### واجهة الويب:
```bash
# تشغيل الخادم
chmod +x web/run-server.sh
./web/run-server.sh

# أو بشكل مباشر
python3 web/server.py

# ثم افتح المتصفح على: http://localhost:8080
```

---

## ⚙️ متطلبات النظام

### الحد الأدنى:
- **نظام التشغيل**: Ubuntu 20.04 أو 22.04
- **المعالج**: 4 أنوية (Intel/AMD)
- **الذاكرة**: 4GB RAM
- **التخزين**: 5GB مساحة فارغة
- **الشبكة**: اتصال بالإنترنت (للتثبيت فقط)

### الموصى به:
- **نظام التشغيل**: Ubuntu 22.04
- **المعالج**: 8 أنوية (Intel i5/AMD Ryzen 5 أو أحدث)
- **الذاكرة**: 8GB RAM
- **التخزين**: 10GB مساحة فارغة
- **كروت الرسوميات**: NVIDIA GPU مع CUDA (اختياري)

---

## 🔧 التكوين والإعدادات

### ملف التكوين الرئيسي:
```yaml
# drone-sim-config.yaml
simulator:
  name: "Drone Simulator"
  version: "1.0.0"

ros2:
  domain_id: 42
  namespace: "drone"

vision:
  object_detection:
    model: "yolov8n.pt"
    confidence_threshold: 0.5
```

### متغيرات البيئة:
```bash
# إضافة إلى ~/.bashrc
source ~/drone-simulator/ros2_env.sh
export DRONE_SIM_HOME="$HOME/drone-simulator"
export DRONE_SIM_CONFIG="$HOME/.config/drone-simulator"
```

---

## 🎯 أوضاع الطيران

### 1. الوضع اليدوي (Manual Mode):
```bash
# التحكم الحر
drone-sim-v2 set-mode manual
```

### 2. الوضع التلقائي (Autonomous Mode):
```bash
# طيران تلقائي
drone-sim-v2 set-mode autonomous
```

### 3. وضع التتبع (Follow Mode):
```bash
# تتبع هدف
drone-sim-v2 set-mode follow
```

### 4. وضع القفل (Lock Mode):
```bash
# قفل على هدف
drone-sim-v2 set-mode lock
```

---

## 📊 واجهة الويب

### الميزات:
- **📈 مراقبة مباشرة** لحالة النظام
- **🎮 لوحة تحكم تفاعلية** لإدارة المحاكي
- **📊 إحصائيات شاملة** للأداء والموارد
- **🎯 أوضاع الطيران** مع التحكم المباشر
- **📝 سجلات مباشرة** للسجلات والأحداث

### الوصول:
1. تشغيل الخادم: `./web/run-server.sh`
2. فتح المتصفح: `http://localhost:8080`
3. استخدام لوحة التحكم

---

## 🛠️ استكشاف الأخطاء

### مشاكل شائعة وحلولها:

#### 1. ROS 2 لا يبدأ:
```bash
# الحل:
source /opt/ros/humble/setup.bash
ros2 daemon stop
ros2 daemon start
```

#### 2. Gazebo لا يعمل:
```bash
# الحل:
export GAZEBO_RESOURCE_PATH=$HOME/.gazebo/models:$GAZEBO_RESOURCE_PATH
gazebo --ros-args --remap __ns:=/drone
```

#### 3. مشاكل في المكتبات:
```bash
# فحص المكتبات:
pip3 list | grep -E "(numpy|opencv|ultralytics)"

# إعادة تثبيت:
pip3 install --upgrade opencv-python ultralytics torch torchvision
```

#### 4. المحاكي لا يستجيب:
```bash
# فحص حالة النظام:
drone-sim status

# عرض السجلات:
drone-sim logs

# إعادة التشغيل:
drone-sim restart
```

### أدوات التشخيص:
```bash
# فحص شامل للنظام
./check-system.sh

# اختبار متقدم
drone-sim-v2 test --verbose

# فحص العمليات
ps aux | grep -E "(ros|gazebo)"

# فحص المنافذ
netstat -tuln | grep :11311
```

---

## 📚 الوثائق الإضافية

- **[دليل المستخدم الشامل](docs/USER_GUIDE.md)** - دليل مفصل للاستخدام
- **[دليل المطور](docs/DEVELOPER_GUIDE.md)** - للمطورين والمساهمين
- **[API Reference](docs/API.md)** - مرجع واجهة البرمجة
- **[الصور والشاشات](docs/SCREENSHOTS.md)** - صور توضيحية

---

## 🤝 المساهمة

نرحب بمساهماتكم! للمشاركة:

1. Fork المشروع
2. إنشاء branch جديد للميزة
3. Commit التغييرات
4. Push للـ branch
5. إنشاء Pull Request

### إرشادات المساهمة:
- اتبع أسلوب الكود الموجود
- أضف اختبارات للميزات الجديدة
- حدث الوثائق
- تأكد من أن الكود يعمل

---

## 📞 الدعم والمساعدة

### 🆘 مشاكل تقنية:
- **GitHub Issues**: [رفع مشكلة](https://github.com/your-repo/drone-simulator/issues)
- **Email Support**: support@drone-simulator.com

### 💬 المجتمعات:
- **Discord**: [انضم للمجتمع](https://discord.gg/drone-simulator)
- **Telegram**: [@drone_simulator](https://t.me/drone_simulator)
- **Reddit**: r/DroneSimulator

### 📧 التواصل:
- **التطوير**: dev@drone-simulator.com
- **الاستفسارات**: info@drone-simulator.com
- **التعاون**: partnerships@drone-simulator.com

---

## 📜 الترخيص

هذا المشروع مرخص تحت رخصة MIT - راجع ملف [LICENSE](LICENSE) للتفاصيل.

---

## 🙏 الشكر والتقدير

شكر خاص لجميع المساهمين والمطورين الذين ساعدوا في تطوير هذا المشروع:

- **ROS 2 Community** - للإطار الرائع
- **Gazebo Team** - لمحاكي الفيزياء المتقدم
- **Ultralytics** - لواجهة YOLO
- **OpenCV Community** - لمكتبة الرؤية الحاسوبية

---

## 📈 الإحصائيات

![GitHub stars](https://img.shields.io/github/stars/your-repo/drone-simulator?style=social)
![GitHub forks](https://img.shields.io/github/forks/your-repo/drone-simulator?style=social)
![GitHub issues](https://img.shields.io/github/issues/your-repo/drone-simulator)
![GitHub license](https://img.shields.io/github/license/your-repo/drone-simulator)

---

## 🚀 البدء السريع

```bash
# 1. تحميل وتثبيت
git clone https://github.com/your-repo/drone-simulator.git
cd drone-simulator
./setup.sh

# 2. اختبار النظام
drone-sim test

# 3. بدء التشغيل
drone-sim start

# 4. فتح واجهة الويب
./web/run-server.sh
# ثم اذهب إلى: http://localhost:8080

# 5. استمتع بالمحاكي! 🎉
```

---

**🎉 مرحباً بك في عالم محاكي الدرون!**

*آخر تحديث: 2025-11-05*  
*الإصدار: 1.0.0*