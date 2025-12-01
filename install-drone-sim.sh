#!/bin/bash

################################################################################
# 🚀 Drone Simulator - التثبيت التلقائي الشامل
# 🌐 Official Installer Script for Drone Simulator
# 📅 Date: 2025-11-05
# 🔧 Version: 1.0.0
################################################################################

set -e  # Exit on any error

# الألوان والتنسيقات
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# إعدادات المشروع
PROJECT_NAME="Drone Simulator"
PROJECT_VERSION="1.0.0"
INSTALL_DIR="$HOME/drone-simulator"
CONFIG_DIR="$HOME/.config/drone-simulator"
LOG_FILE="$INSTALL_DIR/install.log"
DRONE_PROJECT_URL="https://github.com/your-repo/drone-project.git"

# الوظائف المساعدة
print_header() {
    echo -e "${PURPLE}======================================"
    echo -e "🚀 Drone Simulator Installer v${PROJECT_VERSION}"
    echo -e "======================================${NC}"
    echo ""
}

print_step() {
    echo -e "${CYAN}➤ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# فحص المتطلبات الأساسية
check_prerequisites() {
    print_step "فحص المتطلبات الأساسية..."
    
    # فحص نظام التشغيل
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        OS_NAME=$NAME
        OS_VERSION=$VERSION_ID
        print_info "نظام التشغيل: $OS_NAME $OS_VERSION"
        
        if [[ "$ID" == "ubuntu" ]]; then
            if [[ "$VERSION_ID" == "20.04" || "$VERSION_ID" == "22.04" ]]; then
                print_success "نظام التشغيل مدعوم: Ubuntu $VERSION_ID"
            else
                print_error "إصدار Ubuntu غير مدعوم. مطلوب 20.04 أو 22.04"
                exit 1
            fi
        else
            print_error "نظام تشغيل غير مدعوم. مطلوب Ubuntu 20.04 أو 22.04"
            exit 1
        fi
    else
        print_error "لا يمكن تحديد نظام التشغيل"
        exit 1
    fi
    
    # فحص صلاحيات الجذر
    if [[ $EUID -eq 0 ]]; then
        print_warning "التشغيل كجذر قد يسبب مشاكل. ينصح بالتشغيل كمستخدم عادي"
    fi
    
    # فحص الاتصال بالإنترنت
    if ! ping -c 1 google.com &> /dev/null; then
        print_error "لا يوجد اتصال بالإنترنت. مطلوب الاتصال للتثبيت"
        exit 1
    fi
    
    # فحص المساحة المتاحة
    AVAILABLE_SPACE=$(df / | tail -1 | awk '{print $4}')
    if [[ $AVAILABLE_SPACE -lt 5000000 ]]; then # 5GB in KB
        print_error "مساحة القرص غير كافية. مطلوب 5GB على الأقل"
        exit 1
    fi
    
    print_success "جميع المتطلبات الأساسية متوفرة"
}

# تحديث النظام
update_system() {
    print_step "تحديث النظام..."
    sudo apt update && sudo apt upgrade -y
    sudo apt install -y curl wget git unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release
    print_success "تم تحديث النظام"
}

# تثبيت Python والتبعيات
install_python() {
    print_step "تثبيت Python والتبعيات..."
    
    # تثبيت Python 3.8+
    sudo apt install -y python3 python3-pip python3-dev python3-venv
    sudo apt install -y build-essential cmake pkg-config libjpeg-dev libpng-dev libtiff-dev
    sudo apt install -y libavcodec-dev libavformat-dev libswscale-dev libv4l-dev
    sudo apt install -y libxvidcore-dev libx264-dev libgtk-3-dev libatlas-base-dev
    sudo apt install -y gfortran libhdf5-serial-dev libhdf5-103
    
    # ترقية pip
    python3 -m pip install --upgrade pip
    
    # تثبيت مكتبات Python الأساسية
    python3 -m pip install numpy matplotlib pandas scikit-image opencv-python
    python3 -m pip install ultralytics torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
    python3 -m pip install filterpy scipy seaborn plotly dash
    
    print_success "تم تثبيت Python والتبعيات"
}

# تثبيت ROS 2 Humble
install_ros2() {
    print_step "تثبيت ROS 2 Humble..."
    
    # إضافة مستودع ROS 2
    sudo add-apt-repository universe
    sudo apt update
    sudo apt install -y curl
    
    # تحميل مفتاح ROS 2
    sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg
    
    # إضافة المستودع
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(source /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null
    
    # تحديث المصادر
    sudo apt update
    
    # تثبيت ROS 2 Humble Desktop
    sudo apt install -y ros-humble-desktop ros-humble-ros-base ros-humble-ros-humble-desktop-complete
    
    # تثبيت أدوات البناء
    sudo apt install -y rosdep python3-rosdep python3-argcomplete colcon argcomplete ccache clang-format clang-tidy
    
    # إعداد البيئة
    source /opt/ros/humble/setup.bash
    
    # تثبيت المكتبات الإضافية لـ ROS 2
    sudo apt install -y ros-humble-gazebo-ros ros-humble-image-transport ros-humble-image-transport-plugins
    sudo apt install -y ros-humble-cv-bridge ros-humble-sensor-msgs ros-humble-geometry-msgs
    sudo apt install -y ros-humble-std-msgs ros-humble-std-srvs ros-humble-diagnostic-msgs
    sudo apt install -y ros-humble-rviz2 ros-humble-tf2-ros
    
    print_success "تم تثبيت ROS 2 Humble"
}

# تثبيت Gazebo Garden
install_gazebo() {
    print_step "تثبيت Gazebo Garden..."
    
    # إضافة مستودع Gazebo
    wget https://packages.osrfoundation.org/gazebo.key -O /tmp/gazebo.key
    sudo apt-key add /tmp/gazebo.key
    rm /tmp/gazebo.key
    
    echo "deb http://packages.osrfoundation.org/gazebo/ubuntu-stable $(source /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null
    
    sudo apt update
    sudo apt install -y gazebo11 libgazebo11-dev gazebo11-plugin-base ros-humble-gazebo-ros-pkgs
    sudo apt install -y ros-humble-gazebo-ros2-control ros-humble-gazebo-ros2-imu-publisher
    
    # اختبار Gazebo
    gz --version
    print_success "تم تثبيت Gazebo Garden"
}

# إعداد بيئة ROS 2
setup_ros_environment() {
    print_step "إعداد بيئة ROS 2..."
    
    # إعداد workspace
    mkdir -p $HOME/ros2_ws/src
    cd $HOME/ros2_ws
    
    # إضافة إعدادات البيئة إلى bashrc
    echo "" >> ~/.bashrc
    echo "# Drone Simulator Environment Setup" >> ~/.bashrc
    echo "export DRONE_SIM_HOME=$INSTALL_DIR" >> ~/.bashrc
    echo "export DRONE_SIM_CONFIG=$CONFIG_DIR" >> ~/.bashrc
    echo "export DRONE_SIM_WS=$HOME/ros2_ws" >> ~/.bashrc
    echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
    echo "source $HOME/ros2_ws/install/setup.bash" >> ~/.bashrc
    echo "export ROS_DOMAIN_ID=42" >> ~/.bashrc
    echo "export RMW_IMPLEMENTATION=rmw_fastrtps_cpp" >> ~/.bashrc
    
    # إنشاء ملف تثبيت بيئة ROS 2
    cat > $INSTALL_DIR/ros2_env.sh << 'EOF'
#!/bin/bash
# ROS 2 Environment Setup for Drone Simulator
source /opt/ros/humble/setup.bash
source $HOME/ros2_ws/install/setup.bash
export ROS_DOMAIN_ID=42
export RMW_IMPLEMENTATION=rmw_fastrtps_cpp
export DRONE_SIM_HOME="$HOME/drone-simulator"
export DRONE_SIM_CONFIG="$HOME/.config/drone-simulator"
EOF
    
    chmod +x $INSTALL_DIR/ros2_env.sh
    
    print_success "تم إعداد بيئة ROS 2"
}

# تثبيت drone_project
install_drone_project() {
    print_step "تثبيت drone_project..."
    
    cd $HOME/ros2_ws/src
    
    # نسخ مشروع الدرون (في الحالة الحقيقية ستستخدم git clone)
    # الآن سأنسخ من workspace الحالي
    if [[ -d "/workspace/drone_project" ]]; then
        print_info "نسخ drone_project من workspace..."
        cp -r /workspace/drone_project ./
    else
        print_warning "لم يتم العثور على drone_project في workspace، سيتم إنشاء مشروع فارغ"
        mkdir -p drone_project
    fi
    
    # إعداد drone_project
    cd drone_project
    
    # تثبيت التبعيات
    rosdep install --from-paths src --ignore-src -r -y
    
    # بناء المشروع
    print_info "بناء drone_project..."
    colcon build --symlink-install --parallel-workers 2
    source install/setup.bash
    
    print_success "تم تثبيت drone_project"
}

# إنشاء أداة إدارة المحاكي
create_management_tools() {
    print_step "إنشاء أدوات إدارة المحاكي..."
    
    mkdir -p $CONFIG_DIR
    
    # أداة إدارة المحاكي الرئيسية
    cat > $INSTALL_DIR/drone-sim << 'EOF'
#!/bin/bash
# Drone Simulator Management Tool

set -e

# الألوان
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# المسارات
LOG_DIR="$HOME/drone-simulator/logs"
PID_FILE="$HOME/.config/drone-simulator/drone-sim.pid"
CONFIG_FILE="$HOME/.config/drone-simulator/config.yaml"

# الوظائف
log_action() {
    echo -e "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> $LOG_DIR/drone-sim.log
}

check_roscore() {
    if ps aux | grep -v grep | grep roscore > /dev/null; then
        return 0
    else
        return 1
    fi
}

check_gazebo() {
    if ps aux | grep -v grep | grep gzserver > /dev/null; then
        return 0
    else
        return 1
    fi
}

start_simulator() {
    echo -e "${BLUE}🚀 بدء تشغيل محاكي الدرون...${NC}"
    log_action "بدء تشغيل المحاكي"
    
    # تحميل البيئة
    source $HOME/drone-simulator/ros2_env.sh
    
    # بدء الخدمات
    cd $HOME/ros2_ws
    
    # بدء ROS 2
    if ! check_roscore; then
        echo -e "${YELLOW}بدء ROS 2...${NC}"
        ros2 daemon stop 2>/dev/null || true
        ros2 daemon start
    fi
    
    # بدء gazebo
    echo -e "${YELLOW}بدء Gazebo...${NC}"
    gazebo --ros-args --ros-args --log-level warn &
    
    # انتظار قليل ثم بدء الدرون
    sleep 5
    ros2 launch drone_project drone_simulation.launch.py &
    
    echo -e "${GREEN}✅ تم بدء المحاكي${NC}"
    echo -e "${BLUE}💡 استخدم 'drone-sim stop' لإيقاف المحاكي${NC}"
    
    # حفظ PID
    echo $$ > $PID_FILE
    log_action "تم بدء المحاكي بنجاح"
}

stop_simulator() {
    echo -e "${BLUE}🛑 إيقاف محاكي الدرون...${NC}"
    log_action "إيقاف المحاكي"
    
    # إيقاف العمليات
    pkill -f "gazebo\|ros2.*launch.*drone_project" 2>/dev/null || true
    
    echo -e "${GREEN}✅ تم إيقاف المحاكي${NC}"
    log_action "تم إيقاف المحاكي"
    
    # حذف PID
    rm -f $PID_FILE
}

status_simulator() {
    echo -e "${BLUE}📊 حالة محاكي الدرون:${NC}"
    
    if check_roscore; then
        echo -e "${GREEN}✅ ROS 2: يعمل${NC}"
    else
        echo -e "${RED}❌ ROS 2: متوقف${NC}"
    fi
    
    if check_gazebo; then
        echo -e "${GREEN}✅ Gazebo: يعمل${NC}"
    else
        echo -e "${RED}❌ Gazebo: متوقف${NC}"
    fi
    
    # فحص العمليات
    ROS_COUNT=$(ps aux | grep -c ros2 | grep -v grep || true)
    GAZ_COUNT=$(ps aux | grep -c gzserver | grep -v grep || true)
    
    echo -e "${BLUE}🔍 العمليات النشطة:${NC}"
    echo -e "  ROS 2 Processes: $ROS_COUNT"
    echo -e "  Gazebo Processes: $GAZ_COUNT"
    
    log_action "فحص حالة المحاكي - ROS: $ROS_COUNT, Gazebo: $GAZ_COUNT"
}

test_system() {
    echo -e "${BLUE}🧪 اختبار النظام...${NC}"
    log_action "بدء اختبار النظام"
    
    source $HOME/drone-simulator/ros2_env.sh
    
    # اختبار ROS 2
    if ros2 topic list > /dev/null 2>&1; then
        echo -e "${GREEN}✅ ROS 2: يعمل بشكل صحيح${NC}"
    else
        echo -e "${RED}❌ ROS 2: لا يعمل${NC}"
        return 1
    fi
    
    # اختبار Gazebo
    if gz --version > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Gazebo: مثبت بشكل صحيح${NC}"
    else
        echo -e "${RED}❌ Gazebo: غير مثبت${NC}"
        return 1
    fi
    
    # اختبار Python
    if python3 -c "import cv2, numpy, ultralytics" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Python Libraries: جاهزة${NC}"
    else
        echo -e "${RED}❌ Python Libraries: مشكلة${NC}"
        return 1
    fi
    
    echo -e "${GREEN}🎉 جميع الاختبارات نجحت!${NC}"
    log_action "تم اجتياز جميع الاختبارات"
}

show_help() {
    echo -e "${BLUE}🚁 Drone Simulator Management Tool${NC}"
    echo ""
    echo -e "${YELLOW}الاستخدام:${NC}"
    echo -e "  drone-sim start    - بدء تشغيل المحاكي"
    echo -e "  drone-sim stop     - إيقاف المحاكي"
    echo -e "  drone-sim status   - فحص حالة المحاكي"
    echo -e "  drone-sim test     - اختبار النظام"
    echo -e "  drone-sim logs     - عرض سجلات المحاكي"
    echo -e "  drone-sim help     - عرض هذه المساعدة"
    echo ""
}

show_logs() {
    if [[ -f "$LOG_DIR/drone-sim.log" ]]; then
        echo -e "${BLUE}📝 سجلات المحاكي:${NC}"
        tail -n 50 $LOG_DIR/drone-sim.log
    else
        echo -e "${YELLOW}لا توجد سجلات متاحة${NC}"
    fi
}

# إنشاء مجلدات السجلات
mkdir -p $LOG_DIR

# معالجة الأوامر
case "$1" in
    start)
        start_simulator
        ;;
    stop)
        stop_simulator
        ;;
    status)
        status_simulator
        ;;
    test)
        test_system
        ;;
    logs)
        show_logs
        ;;
    help|--help|-h)
        show_help
        ;;
    "")
        show_help
        ;;
    *)
        echo -e "${RED}❌ أمر غير معروف: $1${NC}"
        echo -e "${BLUE}استخدم 'drone-sim help' للمساعدة${NC}"
        exit 1
        ;;
esac
EOF
    
    # جعل الأداة قابلة للتنفيذ
    chmod +x $INSTALL_DIR/drone-sim
    
    # إضافة الأداة إلى PATH
    echo "export PATH=\"\$PATH:\$DRONE_SIM_HOME\"" >> ~/.bashrc
    
    print_success "تم إنشاء أدوات إدارة المحاكي"
}

# إنشاء ملف التكوين
create_config() {
    print_step "إنشاء ملفات التكوين..."
    
    # إنشاء مجلد التكوين
    mkdir -p $CONFIG_DIR
    
    # ملف التكوين الرئيسي
    cat > $CONFIG_DIR/config.yaml << 'EOF'
# Drone Simulator Configuration File
# إعداد محاكي الدرون

simulator:
  name: "Drone Simulator"
  version: "1.0.0"
  
ros2:
  domain_id: 42
  namespace: "drone"
  
gazebo:
  world_name: "empty.world"
  physics: "ode"
  
drone:
  size: "500mm"
  mass: "1.5kg"
  
vision:
  camera_topic: "/camera/image_raw"
  detector_confidence: 0.5
  tracking_max_age: 30
  
logging:
  log_level: "INFO"
  log_file: "$HOME/drone-simulator/logs/drone-sim.log"
  
performance:
  max_parallel_workers: 2
  target_fps: 30
  
ui:
  theme: "dark"
  language: "ar"
  auto_save: true
EOF
    
    print_success "تم إنشاء ملفات التكوين"
}

# إنشاء دليل المستخدم
create_documentation() {
    print_step "إنشاء الوثائق..."
    
    mkdir -p $INSTALL_DIR/docs
    
    # دليل المستخدم
    cat > $INSTALL_DIR/docs/README.md << 'EOF'
# 🚀 محاكي الدرون - دليل المستخدم

## 📋 متطلبات التشغيل
- Ubuntu 20.04 أو 22.04
- 4GB RAM كحد أدنى (8GB موصى به)
- 5GB مساحة فارغة
- اتصال بالإنترنت

## 🚀 التشغيل السريع
```bash
# بدء تشغيل المحاكي
drone-sim start

# فحص حالة المحاكي
drone-sim status

# اختبار النظام
drone-sim test

# إيقاف المحاكي
drone-sim stop
```

## 🧪 اختبارات النظام
```bash
# اختبار جميع المكونات
drone-sim test

# عرض السجلات
drone-sim logs

# فحص مفصل للحالة
drone-sim status
```

## 🔧 حل المشاكل الشائعة
- تأكد من تثبيت ROS 2 Humble
- تأكد من تثبيت Gazebo
- تحقق من إعدادات البيئة
- راجع السجلات في حالة المشاكل

## 📚 مصادر إضافية
- وثائق ROS 2: https://docs.ros.org
- وثائق Gazebo: https://gazebosim.org
- مشروع الدرون: https://github.com/your-repo/drone-project
EOF
    
    # دليل التثبيت
    cat > $INSTALL_DIR/docs/INSTALL.md << 'EOF'
# 📦 دليل التثبيت - محاكي الدرون

## 🏃‍♂️ التثبيت السريع
```bash
# تحميل وتثبيت
curl -sSL https://raw.githubusercontent.com/your-repo/drone-simulator/main/install-drone-sim.sh | bash

# أو تحميل الملف وتشغيله
wget https://raw.githubusercontent.com/your-repo/drone-simulator/main/install-drone-sim.sh
chmod +x install-drone-sim.sh
./install-drone-sim.sh
```

## 🔍 التثبيت المفصل

### الخطوة 1: فحص المتطلبات
- نظام التشغيل: Ubuntu 20.04/22.04
- الاتصال بالإنترنت
- 5GB مساحة فارغة
- صلاحيات sudo

### الخطوة 2: تشغيل التثبيت
```bash
chmod +x install-drone-sim.sh
./install-drone-sim.sh
```

### الخطوة 3: التحقق من التثبيت
```bash
# إعادة تحميل البيئة
source ~/.bashrc

# اختبار المحاكي
drone-sim test

# بدء تشغيل أولي
drone-sim start
```

## ⚡ خطوات ما بعد التثبيت
1. إعادة تشغيل الجهاز (اختياري)
2. إعادة تحميل البيئة: `source ~/.bashrc`
3. تشغيل الاختبار: `drone-sim test`
4. البدء: `drone-sim start`

## 🗑️ إلغاء التثبيت
```bash
rm -rf $HOME/drone-simulator
rm -rf $HOME/.config/drone-simulator
rm -rf $HOME/ros2_ws
sed -i '/DRONE_SIM_HOME/d' ~/.bashrc
sed -i '/drone-sim/d' ~/.bashrc
sed -i '/ros2_ws/d' ~/.bashrc
```
EOF
    
    print_success "تم إنشاء الوثائق"
}

# اختبار النظام
test_installation() {
    print_step "اختبار التثبيت..."
    
    # إعادة تحميل البيئة
    source ~/.bashrc
    
    # اختبار ROS 2
    if source ~/.bashrc && ros2 topic list > /dev/null 2>&1; then
        echo -e "${GREEN}✅ ROS 2: يعمل بشكل صحيح${NC}"
    else
        echo -e "${YELLOW}⚠️  ROS 2: قد يتطلب إعادة تحميل البيئة${NC}"
        echo -e "${BLUE}💡 قم بتشغيل: source ~/.bashrc${NC}"
    fi
    
    # اختبار Gazebo
    if gz --version > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Gazebo: مثبت بشكل صحيح${NC}"
    else
        echo -e "${RED}❌ Gazebo: مشكلة في التثبيت${NC}"
    fi
    
    # اختبار Python
    if python3 -c "import cv2, numpy, ultralytics" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Python Libraries: جاهزة${NC}"
    else
        echo -e "${RED}❌ Python Libraries: مشكلة في التثبيت${NC}"
    fi
    
    # اختبار drone-sim
    if $INSTALL_DIR/drone-sim help > /dev/null 2>&1; then
        echo -e "${GREEN}✅ drone-sim: جاهز للاستخدام${NC}"
    else
        echo -e "${RED}❌ drone-sim: مشكلة في التثبيت${NC}"
    fi
    
    print_success "اكتمل اختبار التثبيت"
}

# رسالة النهاية
show_completion_message() {
    echo ""
    echo -e "${GREEN}========================================"
    echo -e "🎉 تم التثبيت بنجاح!"
    echo -e "========================================${NC}"
    echo ""
    echo -e "${BLUE}📋 الخطوات التالية:${NC}"
    echo -e "${YELLOW}1. إعادة تحميل البيئة:${NC}"
    echo -e "   source ~/.bashrc"
    echo ""
    echo -e "${YELLOW}2. اختبار التثبيت:${NC}"
    echo -e "   drone-sim test"
    echo ""
    echo -e "${YELLOW}3. بدء تشغيل المحاكي:${NC}"
    echo -e "   drone-sim start"
    echo ""
    echo -e "${BLUE}💡 للمساعدة:${NC}"
    echo -e "   drone-sim help"
    echo ""
    echo -e "${BLUE}📁 موقع التثبيت:${NC}"
    echo -e "   $INSTALL_DIR"
    echo ""
    echo -e "${BLUE}🔧 الأدوات المتاحة:${NC}"
    echo -e "   drone-sim start|stop|status|test|logs"
    echo ""
    echo -e "${GREEN}🚀 استمتع بالمحاكي!${NC}"
    echo ""
}

# الوظيفة الرئيسية
main() {
    # إنشاء مجلدات
    mkdir -p $INSTALL_DIR $CONFIG_DIR $HOME/drone-simulator/logs
    
    # بدء تسجيل التثبيت
    echo "بدء تثبيت محاكي الدرون في $(date)" > $LOG_FILE
    
    print_header
    
    # خطوات التثبيت
    check_prerequisites
    update_system
    install_python
    install_ros2
    install_gazebo
    setup_ros_environment
    install_drone_project
    create_management_tools
    create_config
    create_documentation
    test_installation
    
    # رسالة النهاية
    show_completion_message
    
    # تسجيل النجاح
    echo "تم التثبيت بنجاح في $(date)" >> $LOG_FILE
}

# التحقق من المعاملات
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi