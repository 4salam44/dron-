#!/bin/bash

################################################################################
# 🚁 Advanced Drone Simulator Management Tool v2.0
# أداة إدارة محاكي الدرون المتقدمة
# Version: 2.0.0
# Date: 2025-11-05
################################################################################

set -e

# الألوان والتنسيقات
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# إعدادات عامة
TOOL_VERSION="2.0.0"
TOOL_NAME="Drone Simulator Manager"

# المسارات والملفات
HOME_DIR="$HOME"
INSTALL_DIR="$HOME_DIR/drone-simulator"
CONFIG_DIR="$HOME_DIR/.config/drone-simulator"
LOG_DIR="$INSTALL_DIR/logs"
PID_FILE="$CONFIG_DIR/drone-sim.pid"
SOCKET_FILE="/tmp/drone-sim.sock"
BACKUP_DIR="$INSTALL_DIR/backups"

# متغيرات الحالة
SIM_RUNNING=false
ROS_RUNNING=false
GAZEBO_RUNNING=false
VISION_RUNNING=false

# دوال الطباعة
print_header() {
    echo -e "${PURPLE}======================================"
    echo -e "🚁 $TOOL_NAME v$TOOL_VERSION"
    echo -e "======================================${NC}"
    echo ""
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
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

print_step() {
    echo -e "${CYAN}➤ $1${NC}"
}

print_header_colored() {
    local color=$1
    local text=$2
    echo -e "${color}$text${NC}"
}

# فحص التبعيات
check_dependencies() {
    print_step "فحص التبعيات المطلوبة..."
    
    local deps=("python3" "pip3" "curl" "wget" "git")
    local missing=()
    
    for dep in "${deps[@]}"; do
        if ! command -v $dep > /dev/null 2>&1; then
            missing+=("$dep")
        fi
    done
    
    if [[ ${#missing[@]} -gt 0 ]]; then
        print_warning "تبعيات مفقودة: ${missing[*]}"
        print_info "سيتم تثبيتها أثناء التثبيت"
        return 1
    else
        print_success "جميع التبعيات الأساسية متوفرة"
        return 0
    fi
}

# تحميل البيئة
load_environment() {
    # تحميل إعدادات ROS 2
    if [[ -f "$INSTALL_DIR/ros2_env.sh" ]]; then
        source "$INSTALL_DIR/ros2_env.sh"
    fi
    
    # تحميل متغيرات البيئة من bashrc
    if [[ -f ~/.bashrc ]]; then
        # استخراج متغيرات drone-sim فقط
        grep "DRONE_SIM_" ~/.bashrc | while read line; do
            eval "$line"
        done
    fi
}

# فحص حالة النظام
check_system_status() {
    print_step "فحص حالة النظام..."
    
    # فحص ROS 2
    if ps aux | grep -v grep | grep -E "(ros2|rosmaster)" > /dev/null; then
        ROS_RUNNING=true
        print_success "ROS 2: يعمل"
    else
        ROS_RUNNING=false
        print_info "ROS 2: متوقف"
    fi
    
    # فحص Gazebo
    if ps aux | grep -v grep | grep -E "(gzserver|gzclient)" > /dev/null; then
        GAZEBO_RUNNING=true
        print_success "Gazebo: يعمل"
    else
        GAZEBO_RUNNING=false
        print_info "Gazebo: متوقف"
    fi
    
    # فحص العمليات المخصصة
    if ps aux | grep -v grep | grep "drone_" > /dev/null; then
        SIM_RUNNING=true
        print_success "المحاكي: يعمل"
    else
        SIM_RUNNING=false
        print_info "المحاكي: متوقف"
    fi
    
    # تحديد الحالة العامة
    if [[ "$ROS_RUNNING" == true ]] || [[ "$GAZEBO_RUNNING" == true ]]; then
        SIM_RUNNING=true
    fi
    
    echo ""
    print_info "📊 الحالة العامة: $([[ "$SIM_RUNNING" == true ]] && echo "يعمل" || echo "متوقف")"
}

# بدء تشغيل المحاكي (محسن)
start_simulator() {
    print_header_colored "$BLUE" "🚀 بدء تشغيل المحاكي"
    
    if [[ "$SIM_RUNNING" == true ]]; then
        print_warning "المحاكي يعمل بالفعل"
        return 0
    fi
    
    print_step "تحضير البيئة..."
    load_environment
    
    # إنشاء مجلدات ضرورية
    mkdir -p "$LOG_DIR" "$CONFIG_DIR"
    
    # بدء ROS 2 daemon
    if ! pgrep -f "ros2.*daemon" > /dev/null; then
        print_info "بدء ROS 2 daemon..."
        ros2 daemon stop 2>/dev/null || true
        ros2 daemon start || {
            print_error "فشل في بدء ROS 2 daemon"
            return 1
        }
    fi
    
    # بدء Gazebo في الخلفية
    print_info "بدء Gazebo..."
    cd "$HOME/ros2_ws"
    
    # بدء عالم Gazebo
    gazebo --ros-args \
           --ros-args --log-level warn \
           --remap __ns:=/drone \
           > "$LOG_DIR/gazebo.log" 2>&1 &
    
    local gz_pid=$!
    echo $gz_pid > "$CONFIG_DIR/gazebo.pid"
    
    # انتظار بدء Gazebo
    sleep 5
    
    # بدء ROS 2 launch files
    print_info "بدء العقد ROS 2..."
    
    # بدء عقدة التحكم في الدرون
    if [[ -f "$HOME/ros2_ws/install/drone_control/share/drone_control/launch/drone_control.launch.py" ]]; then
        ros2 launch drone_control drone_control.launch.py \
             --ros-args \
             --remap __ns:=/drone \
             > "$LOG_DIR/control.log" 2>&1 &
    fi
    
    # بدء عقدة الرؤية
    if [[ -f "$HOME/ros2_ws/install/drone_vision/share/drone_vision/launch/drone_vision.launch.py" ]]; then
        ros2 launch drone_vision drone_vision.launch.py \
             --ros-args \
             --remap __ns:=/drone \
             > "$LOG_DIR/vision.log" 2>&1 &
    fi
    
    # انتظار بدء جميع الخدمات
    sleep 3
    
    # التحقق من نجاح البدء
    check_system_status
    
    if [[ "$SIM_RUNNING" == true ]]; then
        print_success "✅ تم بدء المحاكي بنجاح!"
        echo $BASHPID > "$PID_FILE"
        
        # إنشاء ملف الحالة
        echo "SIM_RUNNING=true" > "$CONFIG_DIR/status.env"
        echo "START_TIME=$(date)" >> "$CONFIG_DIR/status.env"
        
        print_info "💡 يمكنك مراقبة السجلات باستخدام: drone-sim logs"
    else
        print_error "❌ فشل في بدء المحاكي"
        print_info "تحقق من السجلات: drone-sim logs"
        return 1
    fi
}

# إيقاف المحاكي (محسن)
stop_simulator() {
    print_header_colored "$RED" "🛑 إيقاف المحاكي"
    
    if [[ "$SIM_RUNNING" == false ]]; then
        print_info "المحاكي متوقف بالفعل"
        return 0
    fi
    
    print_step "إيقاف الخدمات تدريجياً..."
    
    # إيقاف عقد ROS 2
    print_info "إيقاف عقد ROS 2..."
    pkill -f "drone_control\|drone_vision" 2>/dev/null || true
    
    # إيقاف Gazebo
    if [[ -f "$CONFIG_DIR/gazebo.pid" ]]; then
        local gz_pid=$(cat "$CONFIG_DIR/gazebo.pid")
        if ps -p $gz_pid > /dev/null 2>&1; then
            print_info "إيقاف Gazebo (PID: $gz_pid)..."
            kill $gz_pid 2>/dev/null || true
            sleep 2
            kill -9 $gz_pid 2>/dev/null || true
        fi
        rm -f "$CONFIG_DIR/gazebo.pid"
    fi
    
    # إيقاف جميع عمليات gazebo
    pkill -f "gazebo\|gzserver\|gzclient" 2>/dev/null || true
    
    # تنظيف ros2 daemon
    ros2 daemon stop 2>/dev/null || true
    
    # إيقاف العمليات المخصصة
    pkill -f "ros2.*launch.*drone" 2>/dev/null || true
    
    # تنظيف ملفات PID
    rm -f "$PID_FILE" "$CONFIG_DIR/status.env"
    
    print_success "✅ تم إيقاف المحاكي"
    
    # سجل وقت الإيقاف
    echo "$(date): تم إيقاف المحاكي" >> "$LOG_DIR/drone-sim.log"
}

# إعادة تشغيل المحاكي
restart_simulator() {
    print_header_colored "$YELLOW" "🔄 إعادة تشغيل المحاكي"
    stop_simulator
    sleep 2
    start_simulator
}

# اختبار النظام الشامل
test_system() {
    print_header_colored "$CYAN" "🧪 اختبار النظام الشامل"
    
    local tests_passed=0
    local tests_total=0
    
    # اختبار Python
    ((tests_total++))
    print_step "اختبار Python 3..."
    if python3 --version > /dev/null 2>&1; then
        local py_version=$(python3 --version)
        print_success "Python: $py_version"
        ((tests_passed++))
    else
        print_error "Python: فشل"
    fi
    
    # اختبار ROS 2
    ((tests_total++))
    print_step "اختبار ROS 2..."
    if ros2 --version > /dev/null 2>&1; then
        local ros_version=$(ros2 --version | head -1)
        print_success "ROS 2: $ros_version"
        
        # اختبار rosdep
        if rosdep update > /dev/null 2>&1; then
            print_success "ROS 2 rosdep: يعمل"
        else
            print_warning "ROS 2 rosdep: مشكلة"
        fi
        ((tests_passed++))
    else
        print_error "ROS 2: غير مثبت"
    fi
    
    # اختبار Gazebo
    ((tests_total++))
    print_step "اختبار Gazebo..."
    if gz --version > /dev/null 2>&1; then
        local gz_version=$(gz --version)
        print_success "Gazebo: $gz_version"
        ((tests_passed++))
    else
        print_error "Gazebo: غير مثبت"
    fi
    
    # اختبار مكتبات Python
    ((tests_total++))
    print_step "اختبار مكتبات Python..."
    local py_libs=("numpy" "cv2" "matplotlib" "ultralytics" "rclpy")
    local libs_ok=0
    
    for lib in "${py_libs[@]}"; do
        if python3 -c "import $lib" > /dev/null 2>&1; then
            print_success "  ✅ $lib"
            ((libs_ok++))
        else
            print_warning "  ⚠️  $lib"
        fi
    done
    
    if [[ $libs_ok -ge 4 ]]; then
        print_success "Python Libraries: $libs_ok/${#py_libs[@]} متوفرة"
        ((tests_passed++))
    else
        print_error "Python Libraries: $libs_ok/${#py_libs[@]} متوفرة"
    fi
    
    # اختبار ROS 2 packages
    ((tests_total++))
    print_step "اختبار ROS 2 packages..."
    local ros_packages=("rclpy" "sensor_msgs" "geometry_msgs" "cv_bridge")
    local packages_ok=0
    
    for pkg in "${ros_packages[@]}"; do
        if python3 -c "import $pkg" > /dev/null 2>&1; then
            print_success "  ✅ $pkg"
            ((packages_ok++))
        else
            print_warning "  ⚠️  $pkg"
        fi
    done
    
    if [[ $packages_ok -ge 3 ]]; then
        print_success "ROS 2 Packages: $packages_ok/${#ros_packages[@]} متوفرة"
        ((tests_passed++))
    else
        print_error "ROS 2 Packages: $packages_ok/${#ros_packages[@]} متوفرة"
    fi
    
    # اختبار المسارات والملفات
    ((tests_total++))
    print_step "اختبار مسارات النظام..."
    local paths_ok=0
    local required_paths=("$INSTALL_DIR" "$CONFIG_DIR" "$HOME/ros2_ws")
    
    for path in "${required_paths[@]}"; do
        if [[ -d "$path" ]]; then
            print_success "  ✅ $path"
            ((paths_ok++))
        else
            print_warning "  ⚠️  $path"
        fi
    done
    
    if [[ $paths_ok -ge 2 ]]; then
        print_success "System Paths: $paths_ok/${#required_paths[@]} متوفرة"
        ((tests_passed++))
    else
        print_error "System Paths: $paths_ok/${#required_paths[@]} متوفرة"
    fi
    
    # عرض النتائج النهائية
    echo ""
    print_header_colored "$BLUE" "📊 نتائج الاختبار"
    print_info "الاختبارات المجتازة: $tests_passed/$tests_total"
    
    local success_rate=$((tests_passed * 100 / tests_total))
    if [[ $success_rate -ge 80 ]]; then
        print_success "✅ النظام جاهز ($success_rate%)"
        return 0
    elif [[ $success_rate -ge 60 ]]; then
        print_warning "⚠️  النظام جاهز جزئياً ($success_rate%)"
        return 1
    else
        print_error "❌ النظام غير جاهز ($success_rate%)"
        return 2
    fi
}

# عرض السجلات
show_logs() {
    print_header_colored "$BLUE" "📝 السجلات المباشرة"
    
    local log_file="$LOG_DIR/drone-sim.log"
    
    if [[ -f "$log_file" ]]; then
        print_info "عرض آخر 50 سطر من السجلات:"
        echo -e "${CYAN}================================================${NC}"
        tail -50 "$log_file" | while read line; do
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
        echo -e "${CYAN}================================================${NC}"
    else
        print_warning "ملف السجلات غير موجود"
    fi
    
    # عرض سجلات Gazebo
    if [[ -f "$LOG_DIR/gazebo.log" ]]; then
        echo ""
        print_info "آخر سطور سجل Gazebo:"
        echo -e "${CYAN}-----------------------------------------------${NC}"
        tail -10 "$LOG_DIR/gazebo.log" | while read line; do
            echo -e "${WHITE}  $line${NC}"
        done
        echo -e "${CYAN}-----------------------------------------------${NC}"
    fi
}

# إنشاء نسخة احتياطية
create_backup() {
    print_header_colored "$YELLOW" "💾 إنشاء نسخة احتياطية"
    
    local backup_name="drone-sim-backup-$(date +%Y%m%d_%H%M%S)"
    local backup_path="$BACKUP_DIR/$backup_name.tar.gz"
    
    mkdir -p "$BACKUP_DIR"
    
    print_step "إنشاء النسخة الاحتياطية..."
    
    tar -czf "$backup_path" \
        "$CONFIG_DIR" \
        "$LOG_DIR" \
        "$HOME/ros2_ws/install" \
        2>/dev/null || {
        print_error "فشل في إنشاء النسخة الاحتياطية"
        return 1
    }
    
    if [[ -f "$backup_path" ]]; then
        local size=$(du -h "$backup_path" | cut -f1)
        print_success "✅ تم إنشاء النسخة الاحتياطية: $backup_name"
        print_info "📁 المسار: $backup_path"
        print_info "💾 الحجم: $size"
    else
        print_error "فشل في إنشاء النسخة الاحتياطية"
        return 1
    fi
}

# استعادة نسخة احتياطية
restore_backup() {
    print_header_colored "$RED" "🔄 استعادة نسخة احتياطية"
    
    # عرض النسخ المتاحة
    if [[ ! -d "$BACKUP_DIR" ]] || [[ -z "$(ls -A "$BACKUP_DIR"/*.tar.gz 2>/dev/null)" ]]; then
        print_warning "لا توجد نسخ احتياطية متاحة"
        return 1
    fi
    
    print_info "النسخ الاحتياطية المتاحة:"
    ls -la "$BACKUP_DIR"/*.tar.gz | while read line; do
        echo -e "${WHITE}  $line${NC}"
    done
    
    echo ""
    read -p "أدخل اسم الملف للاستعادة (بدون .tar.gz): " backup_name
    
    local backup_file="$BACKUP_DIR/${backup_name}.tar.gz"
    
    if [[ ! -f "$backup_file" ]]; then
        print_error "الملف غير موجود: $backup_file"
        return 1
    fi
    
    print_warning "سيتم إيقاف المحاكي قبل الاستعادة"
    read -p "هل أنت متأكد؟ (y/N): " confirm
    
    if [[ $confirm =~ ^[Yy]$ ]]; then
        # إيقاف المحاكي
        stop_simulator
        
        # إنشاء نسخة احتياطية للإعدادات الحالية
        create_backup
        
        # استعادة النسخة المحددة
        print_step "استعادة النسخة..."
        tar -xzf "$backup_file" -C / || {
            print_error "فشل في استعادة النسخة"
            return 1
        }
        
        print_success "✅ تم استعادة النسخة بنجاح"
        print_info "أعد تشغيل المحاكي لاستخدام الإعدادات الجديدة"
    fi
}

# تنظيف النظام
clean_system() {
    print_header_colored "$YELLOW" "🧹 تنظيف النظام"
    
    local cleaned_items=0
    
    # تنظيف السجلات القديمة
    if [[ -d "$LOG_DIR" ]]; then
        local old_logs=$(find "$LOG_DIR" -name "*.log" -mtime +7)
        if [[ -n "$old_logs" ]]; then
            print_step "تنظيف السجلات القديمة..."
            echo "$old_logs" | xargs rm -f
            ((cleaned_items++))
            print_success "تم حذف السجلات القديمة"
        fi
    fi
    
    # تنظيف الملفات المؤقتة
    local temp_files=$(find /tmp -name "*drone*" -mtime +1 2>/dev/null)
    if [[ -n "$temp_files" ]]; then
        print_step "تنظيف الملفات المؤقتة..."
        echo "$temp_files" | xargs rm -f 2>/dev/null || true
        ((cleaned_items++))
        print_success "تم حذف الملفات المؤقتة"
    fi
    
    # تنظيف حزم Python غير المستخدمة
    print_step "تنظيف مكتبات Python غير المستخدمة..."
    pip3 cache purge 2>/dev/null || true
    ((cleaned_items++))
    
    if [[ $cleaned_items -gt 0 ]]; then
        print_success "✅ تم تنظيف $cleaned_items عنصر"
    else
        print_info "النظام نظيف بالفعل"
    fi
}

# عرض المساعدة
show_help() {
    print_header_colored "$BLUE" "📖 المساعدة"
    echo -e "${YELLOW}الاستخدام:${NC}"
    echo -e "  drone-sim-v2 <command> [options]"
    echo ""
    echo -e "${YELLOW}الأوامر الأساسية:${NC}"
    echo -e "  ${GREEN}start${NC}       - بدء تشغيل المحاكي"
    echo -e "  ${RED}stop${NC}        - إيقاف المحاكي"
    echo -e "  ${YELLOW}restart${NC}     - إعادة تشغيل المحاكي"
    echo -e "  ${BLUE}status${NC}      - فحص حالة المحاكي"
    echo -e "  ${CYAN}test${NC}        - اختبار النظام"
    echo ""
    echo -e "${YELLOW}الأوامر المتقدمة:${NC}"
    echo -e "  ${PURPLE}logs${NC}        - عرض السجلات"
    echo -e "  ${BLUE}backup${NC}      - إنشاء نسخة احتياطية"
    echo -e "  ${RED}restore${NC}      - استعادة نسخة احتياطية"
    echo -e "  ${GREEN}clean${NC}       - تنظيف النظام"
    echo -e "  ${YELLOW}web${NC}         - فتح واجهة الويب"
    echo -e "  ${CYAN}config${NC}       - عرض/تعديل الإعدادات"
    echo ""
    echo -e "${YELLOW}أمثلة:${NC}"
    echo -e "  drone-sim-v2 start                    # بدء تشغيل المحاكي"
    echo -e "  drone-sim-v2 test --verbose          # اختبار مفصل"
    echo -e "  drone-sim-v2 logs --follow           # متابعة السجلات"
    echo -e "  drone-sim-v2 backup --auto           # إنشاء نسخة تلقائية"
    echo ""
}

# فتح واجهة الويب
open_web_interface() {
    print_header_colored "$BLUE" "🌐 واجهة الويب"
    
    local web_script="$INSTALL_DIR/web/server.py"
    
    if [[ ! -f "$web_script" ]]; then
        print_error "ملف خادم الويب غير موجود"
        print_info "تأكد من تثبيت النظام بالكامل"
        return 1
    fi
    
    print_info "بدء خادم الويب..."
    print_info "🔗 العنوان: http://localhost:8080"
    print_info "اضغط Ctrl+C للإيقاف"
    echo ""
    
    # بدء الخادم
    python3 "$web_script" --host localhost --port 8080
}

# عرض الحالة التفصيلية
show_detailed_status() {
    print_header_colored "$BLUE" "📊 الحالة التفصيلية"
    
    # الحالة العامة
    if [[ "$SIM_RUNNING" == true ]]; then
        print_success "المحاكي: يعمل"
    else
        print_error "المحاكي: متوقف"
    fi
    
    echo ""
    
    # تفاصيل ROS 2
    if [[ "$ROS_RUNNING" == true ]]; then
        print_success "ROS 2: يعمل"
        
        # عرض المواضيع النشطة
        if command -v ros2 > /dev/null 2>&1; then
            local topic_count=$(ros2 topic list 2>/dev/null | wc -l)
            print_info "المواضيع النشطة: $topic_count"
        fi
        
        # عرض العقد النشطة
        local node_count=$(ps aux | grep -c "rclpy\|ros2" 2>/dev/null || echo "0")
        print_info "العقد النشطة: $node_count"
    else
        print_error "ROS 2: متوقف"
    fi
    
    echo ""
    
    # تفاصيل Gazebo
    if [[ "$GAZEBO_RUNNING" == true ]]; then
        print_success "Gazebo: يعمل"
        
        # عرض العمليات
        local gz_processes=$(ps aux | grep -c "gz" 2>/dev/null || echo "0")
        print_info "عمليات Gazebo: $gz_processes"
    else
        print_error "Gazebo: متوقف"
    fi
    
    echo ""
    
    # استخدام الموارد
    print_info "📊 استخدام الموارد:"
    
    # الذاكرة
    if command -v free > /dev/null 2>&1; then
        local memory_usage=$(free | grep Mem | awk '{printf "%.1f%%", $3/$2 * 100.0}')
        print_info "  الذاكرة: $memory_usage"
    fi
    
    # القرص
    if command -v df > /dev/null 2>&1; then
        local disk_usage=$(df -h / | tail -1 | awk '{print $5}')
        print_info "  القرص: $disk_usage"
    fi
    
    echo ""
    
    # وقت التشغيل
    if [[ -f "$CONFIG_DIR/status.env" ]]; then
        local start_time=$(grep "START_TIME" "$CONFIG_DIR/status.env" 2>/dev/null | cut -d= -f2)
        if [[ -n "$start_time" ]]; then
            print_info "⏰ وقت البدء: $start_time"
        fi
    fi
}

# الدالة الرئيسية
main() {
    local command="${1:-help}"
    
    # تحميل البيئة
    load_environment
    
    case "$command" in
        start)
            start_simulator
            ;;
        stop)
            stop_simulator
            ;;
        restart)
            restart_simulator
            ;;
        status)
            check_system_status
            show_detailed_status
            ;;
        test)
            test_system
            ;;
        logs)
            show_logs
            ;;
        backup)
            create_backup
            ;;
        restore)
            restore_backup
            ;;
        clean)
            clean_system
            ;;
        web)
            open_web_interface
            ;;
        help|--help|-h|"")
            show_help
            ;;
        *)
            print_error "أمر غير معروف: $command"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# التحقق من المعاملات
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi