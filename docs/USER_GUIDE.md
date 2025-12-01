# 🚁 دليل المستخدم الشامل - محاكي الدرون

## 📋 جدول المحتويات
1. [مقدمة](#مقدمة)
2. [متطلبات النظام](#متطلبات-النظام)
3. [التثبيت](#التثبيت)
4. [الاستخدام](#الاستخدام)
5. [أوضاع الطيران](#أوضاع-الطيران)
6. [إدارة النظام](#إدارة-النظام)
7. [استكشاف الأخطاء](#استكشاف-الأخطاء)
8. [الأسئلة الشائعة](#الأسئلة-الشائعة)
9. [المراجع والمصادر](#المراجع-والمصادر)

---

## 🌟 مقدمة

### ما هو محاكي الدرون؟
محاكي الدرون هو نظام شامل لمحاكاة طائرات الدرون في بيئة افتراضية واقعية. يوفر المحاكي:

- 🎯 **محاكاة فيزيائية دقيقة** باستخدام Gazebo
- 🧠 **نظام تحكم متقدم** مع ROS 2
- 👁️ **رؤية حاسوبية** مع YOLO v8 وتتبع الأهداف
- 🛡️ **أمان وواقعية** عالية في المحاكاة
- 🎮 **سهولة في الاستخدام** مع أدوات إدارة بسيطة

### المزايا الرئيسية:
- **تعلم آمن**: محاكاة بدلاً من الطيران الحقيقي
- **تكلفة منخفضة**: بدون الحاجة لطائرات حقيقية
- **تحكم كامل**: إمكانية اختبار جميع السيناريوهات
- **مرونة عالية**: قابل للتخصيص والتطوير

---

## 💻 متطلبات النظام

### الحد الأدنى:
- **نظام التشغيل**: Ubuntu 20.04 أو 22.04
- **المعالج**: 4 أنوية (Intel/AMD)
- **الذاكرة**: 4GB RAM
- **التخزين**: 5GB مساحة فارغة
- **الشبكة**: اتصال بالإنترنت للتثبيت

### الموصى به:
- **نظام التشغيل**: Ubuntu 22.04
- **المعالج**: 8 أنوية (Intel i5/AMD Ryzen 5 أو أحدث)
- **الذاكرة**: 8GB RAM
- **التخزين**: 10GB مساحة فارغة
- **كروت الرسوميات**: NVIDIA GPU مع CUDA (اختياري)

### متطلبات البرمجيات:
```bash
# فحص متطلبات النظام
./check-system.sh
```

---

## 🚀 التثبيت

### الطريقة السريعة (المستحسنة):
```bash
# 1. تحميل الحزمة
curl -sSL https://github.com/your-repo/drone-simulator/archive/main.zip
unzip main.zip
cd drone-simulator-main

# 2. تشغيل الإعداد السريع
chmod +x setup.sh
./setup.sh

# 3. اختيار تثبيت شامل
# اختر الخيار 1 للتثبيت الكامل
```

### التثبيت اليدوي:
```bash
# 1. فحص النظام أولاً
chmod +x check-system.sh
./check-system.sh

# 2. تشغيل المثبت
chmod +x install-drone-sim.sh
./install-drone-sim.sh

# 3. إعادة تحميل البيئة
source ~/.bashrc

# 4. اختبار التثبيت
drone-sim test
```

### التحقق من التثبيت:
```bash
# فحص حالة النظام
drone-sim status

# اختبار جميع المكونات
drone-sim test

# بدء أول تشغيل
drone-sim start
```

---

## 🎮 الاستخدام

### الأوامر الأساسية:
```bash
# بدء تشغيل المحاكي
drone-sim start

# إيقاف المحاكي
drone-sim stop

# فحص حالة المحاكي
drone-sim status

# اختبار النظام
drone-sim test

# عرض السجلات
drone-sim logs

# عرض المساعدة
drone-sim help
```

### إعداد البيئة:
```bash
# إضافة متغيرات البيئة
echo "source $HOME/drone-simulator/ros2_env.sh" >> ~/.bashrc
source ~/.bashrc

# أو تحميل البيئة يدوياً
source $HOME/drone-simulator/ros2_env.sh
```

### مراقبة النظام:
```bash
# عرض العمليات النشطة
ps aux | grep ros
ps aux | grep gz

# مراقبة استهلاك الذاكرة
free -h
top | head -10

# فحص المساحة
df -h

# مراقبة الشبكة
netstat -tuln | grep :11311
```

---

## 🚁 أوضاع الطيران

### 1. الوضع اليدوي (Manual Mode):
الطيران الحر مع التحكم الكامل:

```bash
# تفعيل الوضع اليدوي
ros2 topic pub /drone/mode std_msgs/String "data: 'manual'"

# التحكم في السرعة
ros2 topic pub /drone/cmd_vel geometry_msgs/Twist "linear:
  x: 1.0
  y: 0.0
  z: 0.0
angular:
  x: 0.0
  y: 0.0
  z: 0.5"
```

### 2. الوضع التلقائي (Autonomous Mode):
طيران تلقائي مع أهداف محددة:

```bash
# تفعيل الوضع التلقائي
ros2 topic pub /drone/mode std_msgs/String "data: 'autonomous'"

# إرسال هدف للمتابعة
ros2 topic pub /drone/target geometry_msgs/Pose "position:
  x: 5.0
  y: 3.0
  z: 2.0"
```

### 3. وضع التتبع (Follow Mode):
تتبع هدف متحرك:

```bash
# تفعيل وضع التتبع
ros2 topic pub /drone/mode std_msgs/String "data: 'follow'"

# بدء التتبع
ros2 topic pub /drone/tracking std_msgs/Bool "data: true"
```

### 4. وضع القفل (Lock Mode):
قفل على هدف ومتابعة مستمرة:

```bash
# تفعيل وضع القفل
ros2 topic pub /drone/mode std_msgs/String "data: 'lock'"

# قفل على الهدف
ros2 topic pub /drone/lock std_msgs/String "data: 'target_1'"
```

### 5. وضع الإقلاع والهبوط:
```bash
# إقلاع
ros2 topic pub /drone/command std_msgs/String "data: 'takeoff'"

# هبوط
ros2 topic pub /drone/command std_msgs/String "data: 'land'"
```

---

## 🛠️ إدارة النظام

### مراقبة الأداء:
```bash
# مراقبة حالة ROS 2
ros2 topic list

# مراقبة الحساسات
ros2 topic echo /drone/pose --no-arr

# مراقبة الرؤية
ros2 topic echo /drone/vision/detections --no-arr
```

### إدارة السجلات:
```bash
# عرض السجلات الحديثة
drone-sim logs

# مراقبة السجلات المباشرة
tail -f $HOME/drone-simulator/logs/drone-sim.log

# تنظيف السجلات القديمة
find $HOME/drone-simulator/logs -name "*.log" -mtime +7 -delete
```

### النسخ الاحتياطية:
```bash
# إنشاء نسخة احتياطية
tar -czf backup_$(date +%Y%m%d_%H%M%S).tar.gz \
    $HOME/.config/drone-simulator/ \
    $HOME/drone-simulator/logs/

# استعادة نسخة احتياطية
tar -xzf backup_20251105_120000.tar.gz -C $HOME/
```

### التحديث والصيانة:
```bash
# تحديث النظام
sudo apt update && sudo apt upgrade -y

# تحديث Python packages
pip3 install --upgrade pip numpy opencv-python

# فحص سلامة النظام
drone-sim test

# تنظيف الملفات المؤقتة
find /tmp -name "*drone*" -mtime +1 -delete
```

---

## 🔧 استكشاف الأخطاء

### مشاكل التثبيت:

#### خطأ: ROS 2 غير موجود
```bash
# الحل:
source /opt/ros/humble/setup.bash
echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
source ~/.bashrc
```

#### خطأ: Gazebo لا يبدأ
```bash
# الحل:
sudo apt update
sudo apt install -y gazebo11 libgazebo11-dev
export GAZEBO_RESOURCE_PATH=$HOME/.gazebo/models:$GAZEBO_RESOURCE_PATH
```

#### خطأ: مشاكل في Python libraries
```bash
# الحل:
pip3 install --upgrade numpy opencv-python ultralytics
pip3 install --force-reinstall opencv-python
```

### مشاكل التشغيل:

#### المحاكي لا يبدأ:
```bash
# خطوات التشخيص:
1. فحص حالة النظام: drone-sim status
2. عرض السجلات: drone-sim logs  
3. إعادة التشغيل: drone-sim stop && drone-sim start
4. فحص المنافذ: netstat -tuln | grep 11311
```

#### ROS 2 لا يتصل:
```bash
# خطوات الإصلاح:
1. فحص ROS_DOMAIN_ID: echo $ROS_DOMAIN_ID
2. إعادة تشغيل ROS daemon:
   ros2 daemon stop
   ros2 daemon start
3. فحص البيئة: echo $ROS_DISTRO
```

#### مشاكل الرؤية:
```bash
# فحص متطلبات الرؤية:
python3 -c "import cv2, numpy, ultralytics; print('All libraries OK')"

# إعادة تثبيت المكتبات:
pip3 install --upgrade opencv-python ultralytics torch torchvision
```

### مشاكل الأداء:

#### بطء في المحاكاة:
```bash
# تحسين الأداء:
1. خفض دقة العرض في Gazebo
2. تقليل عدد المواضيع النشطة
3. زيادة real_time_factor
4. فحص استخدام الذاكرة: free -h
```

#### ارتفاع استهلاك الذاكرة:
```bash
# حلول الذاكرة:
1. إيقاف العمليات غير المطلوبة
2. تنظيف السجلات القديمة
3. إعادة تشغيل النظام
4. زيادة حجم Swap: sudo fallocate -l 2G /swapfile
```

---

## ❓ الأسئلة الشائعة

### Q1: هل يمكن تشغيل المحاكي على Windows؟
**A**: حالياً المحاكي يدعم Ubuntu فقط. يمكن استخدام WSL2 مع Ubuntu.

### Q2: كم من الوقت يستغرق التثبيت؟
**A**: التثبيت الكامل يستغرق 30-60 دقيقة حسب سرعة الإنترنت ومواصفات الجهاز.

### Q3: هل يمكن استخدام GPU لتسريع المعالجة؟
**A**: نعم، المحاكي يدعم CUDA للرسوميات المحددة. راجع ملف التكوين.

### Q4: كيف أحفظ إعداداتي؟
**A**: الإعدادات تُحفظ في `$HOME/.config/drone-simulator/config.yaml`

### Q5: هل يمكن تخصيص الدرون؟
**A**: نعم، يمكن تعديل ملف التكوين وإعدادات النموذج ثلاثي الأبعاد.

### Q6: كيف أتعلم استخدام أوضاع الطيران؟
**A**: راجع [قسم أوضاع الطيران](#أوضاع-الطيران) والتطبيق العملي.

### Q7: ما هي متطلبات الإنترنت؟
**A**: مطلوب للتثبيت فقط. يمكن تشغيل المحاكي دون إنترنت.

### Q8: كيف أحدث المحاكي؟
**A**: احصل على النسخة الجديدة من GitHub وأعد تشغيل المثبت.

---

## 📚 المراجع والمصادر

### وثائق رسمية:
- **ROS 2**: https://docs.ros.org/en/humble/
- **Gazebo**: https://gazebosim.org/docs/
- **YOLO**: https://docs.ultralytics.com/

### روابط مفيدة:
- **مشروع الدرون**: https://github.com/your-repo/drone-project
- **دليل المطور**: [DEVELOPER.md](./DEVELOPER.md)
- **واجهة البرمجة**: [API.md](./API.md)

### مجتمعات الدعم:
- **ROS 2 Community**: https://discourse.ros.org/
- **Gazebo Forum**: https://community.gazebosim.org/
- **GitHub Issues**: https://github.com/your-repo/drone-simulator/issues

---

## 🏁 الخلاصة

محاكي الدرون يوفر بيئة تعليمية وتطبيقية شاملة لتعلم وتطوير تقنيات الدرونات. مع الأدوات البسيطة والوثائق المفصلة، يمكن للمستخدمين البدء بسرعة والتطور تدريجياً نحو تطبيقات معقدة.

**نصائح للنجاح:**
- ابدأ بالأوضاع البسيطة قبل التعقيد
- استخدم السجلات لتشخيص المشاكل
- اطلع على أمثلة التطبيق العملي
- انضم للمجتمعات للحصول على الدعم

---

*آخر تحديث: 2025-11-05*  
*الإصدار: 1.0.0*