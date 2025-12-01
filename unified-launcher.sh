#!/bin/bash

################################################################################
# 🚁 Drone Simulator Unified Launcher
# مشغل موحد لمحاكي الدرون - جميع الأدوات في مكان واحد
# Version: 2.0.0
# Date: 2025-11-05
################################################################################

set -e

# إعدادات عامة
TOOL_VERSION="2.0.0"
TOOL_NAME="Drone Simulator Unified Launcher"

# الألوان والتنسيقات
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# المسارات
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"

# دوال الطباعة
print_banner() {
    clear
    echo -e "${PURPLE}┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓"
    echo -e "┃                                                                 ┃"
    echo -e "┃              🚁 DRONE SIMULATOR UNIFIED LAUNCHER 🚁            ┃"
    echo -e "┃                                                                 ┃"
    echo -e "┃                 الإصدار $TOOL_VERSION - البدء السريع                    ┃"
    echo -e "┃                                                                 ┃"
    echo -e "┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛${NC}"
    echo ""
}

print_step() {
    echo -e "${CYAN}➤ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# فحص البيئة
check_environment() {
    print_step "فحص البيئة..."
    
    # فحص نظام التشغيل
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        if [[ "$ID" == "ubuntu" ]]; then
            print_success "نظام التشغيل: $NAME $VERSION_ID"
        else
            print_warning "نظام التشغيل غير مدعوم: $NAME"
        fi
    fi
    
    # فحص Python
    if command -v python3 > /dev/null 2>&1; then
        local py_version=$(python3 --version)
        print_success "Python: $py_version"
    else
        print_error "Python 3 غير متوفر"
    fi
    
    # فحص Git
    if command -v git > /dev/null 2>&1; then
        print_success "Git متوفر"
    else
        print_warning "Git غير متوفر"
    fi
}

# بناء القائمة الرئيسية
show_main_menu() {
    echo -e "${BLUE}📋 القائمة الرئيسية:${NC}"
    echo ""
    
    local menu_items=(
        "🚀 تثبيت النظام الكامل"
        "🔍 فحص النظام والتكوين"
        "🎮 تشغيل المحاكي"
        "🛑 إيقاف المحاكي"
        "🌐 واجهة الويب"
        "🧪 اختبار النظام"
        "📊 عرض الحالة"
        "📝 عرض السجلات"
        "💾 إدارة النسخ"
        "⚙️ إعدادات متقدمة"
        "🧹 تنظيف النظام"
        "📖 المساعدة"
        "❌ خروج"
    )
    
    for i in "${!menu_items[@]}"; do
        local num=$((i + 1))
        local item="${menu_items[i]}"
        local color="${GREEN}"
        
        case $num in
            1|3|4|5) color="${GREEN}" ;;
            2|6|7|8) color="${BLUE}" ;;
            9|10) color="${YELLOW}" ;;
            11) color="${PURPLE}" ;;
            12) color="${CYAN}" ;;
            13) color="${RED}" ;;
        esac
        
        printf -v padded_num "%2s" "$num"
        printf "  ${color}[%s] %s${NC}\n" "$padded_num" "$item"
        echo ""
    done
}

# تثبيت النظام الكامل
install_full_system() {
    print_step "تثبيت النظام الكامل..."
    
    local installer="install-drone-sim.sh"
    
    if [[ ! -f "$installer" ]]; then
        print_error "ملف التثبيت غير موجود: $installer"
        print_info "تأكد من وجود جميع ملفات الحزمة"
        return 1
    fi
    
    chmod +x "$installer"
    
    print_warning "سيتم تثبيت ROS 2 و Gazebo وجميع المكتبات"
    print_warning "هذا قد يستغرق 30-60 دقيقة"
    print_warning "تأكد من الاتصال بالإنترنت稳定"
    
    echo ""
    read -p "هل تريد المتابعة؟ (y/N): " confirm
    
    if [[ $confirm =~ ^[Yy]$ ]]; then
        echo ""
        print_info "بدء التثبيت..."
        echo ""
        ./"$installer"
        
        echo ""
        print_success "تم التثبيت بنجاح!"
        print_info "أعد تحميل البيئة: source ~/.bashrc"
    else
        print_info "تم إلغاء التثبيت"
    fi
}

# فحص النظام
check_system_comprehensive() {
    print_step "فحص النظام الشامل..."
    
    local checker="check-system.sh"
    
    if [[ -f "$checker" ]]; then
        chmod +x "$checker"
        ./"$checker"
    else
        print_error "ملف فحص النظام غير موجود: $checker"
        
        # فحص يدوي
        print_info "فحص يدوي للملفات المطلوبة:"
        
        local required_files=(
            "install-drone-sim.sh"
            "setup.sh" 
            "drone-sim-config.yaml"
            "README.md"
        )
        
        for file in "${required_files[@]}"; do
            if [[ -f "$file" ]]; then
                print_success "✅ $file"
            else
                print_error "❌ $file مفقود"
            fi
        done
    fi
}

# تشغيل المحاكي
start_simulator() {
    print_step "تشغيل المحاكي..."
    
    # محاولة استخدام الأداة المتقدمة أولاً
    if [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh start
    # ثم الأداة الأساسية
    elif [[ -f "$HOME/drone-simulator/drone-sim" ]]; then
        "$HOME/drone-simulator/drone-sim" start
    # أخيراً الأداة البسيطة
    elif [[ -f "quick-start.sh" ]]; then
        chmod +x quick-start.sh
        ./quick-start.sh
    else
        print_error "لا توجد أدوات تشغيل متوفرة"
        print_info "تأكد من تثبيت النظام أولاً"
    fi
}

# إيقاف المحاكي
stop_simulator() {
    print_step "إيقاف المحاكي..."
    
    if [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh stop
    elif [[ -f "$HOME/drone-simulator/drone-sim" ]]; then
        "$HOME/drone-simulator/drone-sim" stop
    else
        # إيقاف عام
        print_info "إيقاف جميع العمليات المرتبطة بالمحاكي..."
        pkill -f "drone\|gazebo\|ros2.*launch" 2>/dev/null || true
        print_success "تم الإيقاف"
    fi
}

# واجهة الويب
launch_web_interface() {
    print_step "تشغيل واجهة الويب..."
    
    if [[ -f "web/run-server.sh" ]]; then
        chmod +x web/run-server.sh
        echo ""
        print_info "تشغيل الخادم..."
        print_info "🔗 العنوان: http://localhost:8080"
        print_info "اضغط Ctrl+C للإيقاف"
        echo ""
        ./web/run-server.sh
    elif [[ -f "web/server.py" ]]; then
        print_info "تشغيل خادم Python..."
        python3 web/server.py
    else
        print_error "ملفات واجهة الويب غير موجودة"
        print_info "تأكد من تثبيت النظام بالكامل"
    fi
}

# اختبار النظام
test_system_comprehensive() {
    print_step "اختبار النظام الشامل..."
    
    if [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh test
    elif [[ -f "$HOME/drone-simulator/drone-sim" ]]; then
        "$HOME/drone-simulator/drone-sim" test
    else
        print_info "اختبار يدوي..."
        
        # فحص ROS 2
        if ros2 --version > /dev/null 2>&1; then
            print_success "ROS 2: يعمل"
        else
            print_error "ROS 2: لا يعمل"
        fi
        
        # فحص Gazebo
        if gz --version > /dev/null 2>&1; then
            print_success "Gazebo: يعمل"
        else
            print_error "Gazebo: لا يعمل"
        fi
        
        # فحص مكتبات Python
        if python3 -c "import cv2, numpy" > /dev/null 2>&1; then
            print_success "Python Libraries: متوفرة"
        else
            print_error "Python Libraries: مشكلة"
        fi
    fi
}

# عرض الحالة
show_system_status() {
    print_step "عرض حالة النظام..."
    
    if [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh status
        ./scripts/drone-sim-v2.sh detailed_status
    elif [[ -f "$HOME/drone-simulator/drone-sim" ]]; then
        "$HOME/drone-simulator/drone-sim" status
    else
        # فحص عام
        print_info "فحص عام لحالة النظام:"
        
        # فحص العمليات
        if ps aux | grep -v grep | grep ros > /dev/null; then
            print_success "ROS 2: يعمل"
        else
            print_info "ROS 2: متوقف"
        fi
        
        if ps aux | grep -v grep | grep gazebo > /dev/null; then
            print_success "Gazebo: يعمل"
        else
            print_info "Gazebo: متوقف"
        fi
        
        # عرض الموارد
        echo ""
        print_info "📊 استخدام الموارد:"
        echo -e "  ${BLUE}الذاكرة:${NC} $(free -h | grep Mem | awk '{print $3 "/" $2}')"
        echo -e "  ${BLUE}القرص:${NC} $(df -h / | tail -1 | awk '{print $3 "/" $2 " (" $5 ")"}')"
        
        # uptime
        echo -e "  ${BLUE}وقت التشغيل:${NC} $(uptime -p 2>/dev/null || uptime | awk -F'up' '{print $2}' | awk -F',' '{print $1}')"
    fi
}

# عرض السجلات
show_logs() {
    print_step "عرض سجلات النظام..."
    
    if [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh logs
    elif [[ -f "$HOME/drone-simulator/drone-sim" ]]; then
        "$HOME/drone-simulator/drone-sim" logs
    else
        local log_file="$HOME/drone-simulator/logs/drone-sim.log"
        
        if [[ -f "$log_file" ]]; then
            echo -e "${BLUE}آخر 30 سطر من السجلات:${NC}"
            echo ""
            tail -30 "$log_file" | while read line; do
                if [[ $line == *"ERROR"* ]]; then
                    echo -e "${RED}  $line${NC}"
                elif [[ $line == *"WARNING"* ]]; then
                    echo -e "${YELLOW}  $line${NC}"
                elif [[ $line == *"INFO"* ]]; then
                    echo -e "${GREEN}  $line${NC}"
                else
                    echo -e "${WHITE}  $line${NC}"
                fi
            done
        else
            print_warning "ملف السجلات غير موجود"
            print_info "تأكد من تشغيل المحاكي مرة واحدة على الأقل"
        fi
    fi
}

# إدارة النسخ الاحتياطية
manage_backups() {
    print_step "إدارة النسخ الاحتياطية..."
    
    if [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        
        echo -e "${YELLOW}خيارات النسخ:${NC}"
        echo "1. إنشاء نسخة احتياطية"
        echo "2. استعادة نسخة"
        echo "3. عرض النسخ المتاحة"
        echo ""
        
        read -p "اختر العملية (1-3): " choice
        
        case $choice in
            1)
                ./scripts/drone-sim-v2.sh backup
                ;;
            2)
                ./scripts/drone-sim-v2.sh restore
                ;;
            3)
                local backup_dir="$HOME/drone-simulator/backups"
                if [[ -d "$backup_dir" ]]; then
                    print_info "النسخ المتاحة:"
                    ls -la "$backup_dir"/*.tar.gz 2>/dev/null || echo "لا توجد نسخ"
                else
                    print_info "لا توجد مجلد نسخ احتياطية"
                fi
                ;;
        esac
    else
        print_error "أداة النسخ الاحتياطية غير متوفرة"
    fi
}

# إعدادات متقدمة
advanced_settings() {
    echo -e "${YELLOW}إعدادات متقدمة:${NC}"
    echo ""
    echo "1. تعديل ملف التكوين"
    echo "2. إعدادات ROS 2"
    echo "3. إعدادات Gazebo"
    echo "4. متغيرات البيئة"
    echo "5. اختبار الاتصال"
    echo "0. رجوع"
    echo ""
    
    read -p "اختر الإعداد (0-5): " setting_choice
    
    case $setting_choice in
        1)
            local config_file="drone-sim-config.yaml"
            if [[ -f "$config_file" ]]; then
                print_info "فتح ملف التكوين: $config_file"
                echo "استخدم محرر النصوص لفتح الملف:"
                echo "  nano $config_file"
                echo "  أو"
                echo "  gedit $config_file"
            else
                print_error "ملف التكوين غير موجود"
            fi
            ;;
        2)
            print_info "إعدادات ROS 2:"
            echo "  source /opt/ros/humble/setup.bash"
            echo "  export ROS_DOMAIN_ID=42"
            echo ""
            print_info "فحص ROS 2:"
            ros2 topic list 2>/dev/null || echo "ROS 2 غير متاح"
            ;;
        3)
            print_info "إعدادات Gazebo:"
            echo "  export GAZEBO_RESOURCE_PATH=\$HOME/.gazebo/models:\$GAZEBO_RESOURCE_PATH"
            echo ""
            print_info "اختبار Gazebo:"
            gz --version 2>/dev/null || echo "Gazebo غير متاح"
            ;;
        4)
            print_info "متغيرات البيئة المحملة:"
            print_info "  DRONE_SIM_HOME: ${DRONE_SIM_HOME:-غير محدد}"
            print_info "  DRONE_SIM_CONFIG: ${DRONE_SIM_CONFIG:-غير محدد}"
            print_info "  ROS_DISTRO: ${ROS_DISTRO:-غير محدد}"
            ;;
        5)
            print_info "اختبار الاتصال..."
            if ping -c 1 google.com > /dev/null 2>&1; then
                print_success "الاتصال بالإنترنت: يعمل"
            else
                print_error "الاتصال بالإنترنت: لا يعمل"
            fi
            ;;
        0)
            return
            ;;
    esac
}

# تنظيف النظام
clean_system() {
    print_step "تنظيف النظام..."
    
    if [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh clean
    else
        print_info "تنظيف يدوي..."
        
        # تنظيف السجلات القديمة
        local log_dir="$HOME/drone-simulator/logs"
        if [[ -d "$log_dir" ]]; then
            local old_logs=$(find "$log_dir" -name "*.log" -mtime +7 2>/dev/null)
            if [[ -n "$old_logs" ]]; then
                print_info "حذف السجلات القديمة..."
                echo "$old_logs" | xargs rm -f
                print_success "تم حذف السجلات القديمة"
            fi
        fi
        
        # تنظيف مؤقتة
        find /tmp -name "*drone*" -mtime +1 -delete 2>/dev/null || true
        print_success "تم تنظيف الملفات المؤقتة"
    fi
}

# عرض المساعدة
show_help() {
    echo -e "${BLUE}📖 المساعدة - محاكي الدرون${NC}"
    echo ""
    echo -e "${YELLOW}الملفات المطلوبة:${NC}"
    echo "  install-drone-sim.sh    - المثبت الرئيسي"
    echo "  check-system.sh         - فحص النظام"
    echo "  setup.sh                - الإعداد السريع"
    echo "  quick-start.sh          - البدء السريع"
    echo "  scripts/drone-sim-v2.sh - الأداة المتقدمة"
    echo ""
    echo -e "${YELLOW}مسارات النظام:${NC}"
    echo "  تثبيت:  $HOME/drone-simulator/"
    echo "  تكوين:  $HOME/.config/drone-simulator/"
    echo "  سجلات:  $HOME/drone-simulator/logs/"
    echo ""
    echo -e "${YELLOW}أوامر سريعة:${NC}"
    echo "  drone-sim start/stop/status/test"
    echo "  drone-sim-v2 web/backup/clean"
    echo ""
    echo -e "${YELLOW}مشاكل شائعة:${NC}"
    echo "  • تأكد من Ubuntu 20.04/22.04"
    echo "  • تأكد من 5GB مساحة فارغة"
    echo "  • تأكد من الاتصال بالإنترنت"
    echo "  • استخدم sudo إذا طُلب ذلك"
    echo ""
    echo -e "${YELLOW}الدعم:${NC}"
    echo "  GitHub: https://github.com/your-repo/drone-simulator"
    echo "  Email:  support@drone-simulator.com"
    echo ""
}

# الدالة الرئيسية
main() {
    check_environment
    
    while true; do
        print_banner
        show_main_menu
        
        read -p "اختر رقم العملية (1-13): " choice
        
        case $choice in
            1) install_full_system ;;
            2) check_system_comprehensive ;;
            3) start_simulator ;;
            4) stop_simulator ;;
            5) launch_web_interface ;;
            6) test_system_comprehensive ;;
            7) show_system_status ;;
            8) show_logs ;;
            9) manage_backups ;;
            10) advanced_settings ;;
            11) clean_system ;;
            12) show_help ;;
            13) 
                print_info "شكراً لاستخدام محاكي الدرون! 🚁"
                exit 0
                ;;
            *)
                print_error "اختيار غير صحيح"
                ;;
        esac
        
        echo ""
        read -p "اضغط Enter للمتابعة أو Ctrl+C للخروج..."
    done
}

# التحقق من المعاملات
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi