#!/bin/bash

################################################################################
# 🔍 System Check Script - فحص النظام والتطلبات
# Drone Simulator Pre-Installation System Check
# Version: 1.0.0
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
NC='\033[0m' # No Color

# متغيرات الفحص
ISSUES=0
WARNINGS=0
CHECKS_PASSED=0
TOTAL_CHECKS=0

# الطباعة المساعدة
print_header() {
    echo -e "${PURPLE}======================================"
    echo -e "🔍 Drone Simulator - فحص النظام"
    echo -e "======================================${NC}"
    echo ""
}

print_check() {
    echo -e "${CYAN}➤ $1${NC}"
    ((TOTAL_CHECKS++))
}

print_pass() {
    echo -e "${GREEN}✅ $1${NC}"
    ((CHECKS_PASSED++))
}

print_fail() {
    echo -e "${RED}❌ $1${NC}"
    echo -e "${RED}   $2${NC}"
    ((ISSUES++))
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
    echo -e "${YELLOW}   $2${NC}"
    ((WARNINGS++))
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# فحص نظام التشغيل
check_operating_system() {
    print_check "فحص نظام التشغيل"
    
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        print_info "نظام التشغيل: $NAME $VERSION_ID"
        
        if [[ "$ID" == "ubuntu" ]]; then
            if [[ "$VERSION_ID" == "20.04" ]]; then
                print_pass "Ubuntu 20.04 مدعوم بالكامل"
            elif [[ "$VERSION_ID" == "22.04" ]]; then
                print_pass "Ubuntu 22.04 مدعوم بالكامل"
            elif [[ "$VERSION_ID" == "18.04" ]]; then
                print_warning "Ubuntu 18.04 غير مدعوم رسمياً، قد تحدث مشاكل"
            else
                print_fail "إصدار Ubuntu غير مدعوم" "مطلوب 20.04 أو 22.04"
            fi
        else
            print_fail "نظام التشغيل غير مدعوم" "مطلوب Ubuntu 20.04 أو 22.04"
        fi
    else
        print_fail "لا يمكن تحديد نظام التشغيل" "ملف /etc/os-release غير موجود"
    fi
}

# فحص المعالج
check_processor() {
    print_check "فحص المعالج"
    
    if command -v lscpu > /dev/null 2>&1; then
        CPU_MODEL=$(lscpu | grep "Model name" | cut -d: -f2 | xargs)
        CPU_CORES=$(nproc)
        
        print_info "المعالج: $CPU_MODEL"
        print_info "عدد الأنوية: $CPU_CORES"
        
        if [[ $CPU_CORES -ge 4 ]]; then
            print_pass "عدد الأنوية كافي ($CPU_CORES cores)"
        else
            print_warning "عدد الأنوية قليل" "مُوصى بـ 4 أنوية على الأقل"
        fi
        
        # فحص معمارية المعالج
        ARCH=$(uname -m)
        if [[ "$ARCH" == "x86_64" ]]; then
            print_pass "معمارية المعالج مدعومة (x86_64)"
        else
            print_fail "معمارية غير مدعومة" "مطلوب x86_64"
        fi
    else
        print_warning "لا يمكن فحص المعالج" "lscpu غير متوفر"
    fi
}

# فحص الذاكرة
check_memory() {
    print_check "فحص الذاكرة"
    
    if [[ -f /proc/meminfo ]]; then
        TOTAL_MEM=$(grep MemTotal /proc/meminfo | awk '{print int($2/1024)}')
        
        print_info "الذاكرة الإجمالية: ${TOTAL_MEM}MB"
        
        if [[ $TOTAL_MEM -ge 8192 ]]; then
            print_pass "الذاكرة ممتازة (${TOTAL_MEM}MB)"
        elif [[ $TOTAL_MEM -ge 4096 ]]; then
            print_pass "الذاكرة كافية (${TOTAL_MEM}MB)"
        elif [[ $TOTAL_MEM -ge 2048 ]]; then
            print_warning "الذاكرة قليلة" "مُوصى بـ 4GB على الأقل"
        else
            print_fail "الذاكرة غير كافية" "مطلوب 2GB على الأقل، مُوصى بـ 4GB"
        fi
    else
        print_warning "لا يمكن فحص الذاكرة" "ملف /proc/meminfo غير موجود"
    fi
}

# فحص مساحة القرص
check_disk_space() {
    print_check "فحص مساحة القرص"
    
    # فحص المساحة المتاحة
    AVAILABLE_SPACE=$(df / | tail -1 | awk '{print int($4/1024/1024)}')  # GB
    
    print_info "المساحة المتاحة: ${AVAILABLE_SPACE}GB"
    
    if [[ $AVAILABLE_SPACE -ge 10 ]]; then
        print_pass "مساحة القرص ممتازة (${AVAILABLE_SPACE}GB)"
    elif [[ $AVAILABLE_SPACE -ge 5 ]]; then
        print_pass "مساحة القرص كافية (${AVAILABLE_SPACE}GB)"
    elif [[ $AVAILABLE_SPACE -ge 2 ]]; then
        print_warning "مساحة القرص قليلة" "مطلوب 5GB على الأقل"
    else
        print_fail "مساحة القرص غير كافية" "مطلوب 2GB على الأقل"
    fi
    
    # فحص نوع نظام الملفات
    FILESYSTEM=$(df -T / | tail -1 | awk '{print $2}')
    if [[ "$FILESYSTEM" == "ext4" || "$FILESYSTEM" == "btrfs" ]]; then
        print_pass "نوع نظام الملفات مدعوم ($FILESYSTEM)"
    else
        print_warning "نوع نظام الملفات غير مختبر" "قد تحدث مشاكل مع $FILESYSTEM"
    fi
}

# فحص الاتصال بالإنترنت
check_internet() {
    print_check "فحص الاتصال بالإنترنت"
    
    # فحص الاتصال باستخدام ping
    if ping -c 1 google.com > /dev/null 2>&1; then
        print_pass "الاتصال بالإنترنت يعمل"
        
        # فحص سرعة الاتصال
        if ping -c 3 google.com > /dev/null 2>&1; then
            AVG_TIME=$(ping -c 3 google.com | tail -1 | awk -F '/' '{print $5}')
            print_info "متوسط زمن الاستجابة: ${AVG_TIME}ms"
        fi
    else
        print_fail "لا يوجد اتصال بالإنترنت" "مطلوب للاتصال بمستودعات البرمجيات"
    fi
    
    # فحص الوصول لمخازن ROS 2
    if curl -s --head https://packages.ros.org > /dev/null 2>&1; then
        print_pass "الوصول لمخازن ROS 2 متوفر"
    else
        print_warning "مشكلة في الوصول لمخازن ROS 2" "قد تكون بطيئة"
    fi
}

# فحص Python
check_python() {
    print_check "فحص Python"
    
    if command -v python3 > /dev/null 2>&1; then
        PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
        PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d. -f1)
        PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d. -f2)
        
        print_info "Python الإصدار: $PYTHON_VERSION"
        
        if [[ $PYTHON_MAJOR -eq 3 && $PYTHON_MINOR -ge 8 ]]; then
            print_pass "Python مدعوم ($PYTHON_VERSION)"
            
            # فحص pip
            if python3 -m pip --version > /dev/null 2>&1; then
                print_pass "pip متوفر"
            else
                print_fail "pip غير متوفر" "مطلوب لتثبيت المكتبات"
            fi
        else
            print_fail "Python غير مدعوم" "مطلوب Python 3.8+"
        fi
    else
        print_fail "Python 3 غير متوفر" "مطلوب Python 3.8+"
    fi
}

# فحص Git
check_git() {
    print_check "فحص Git"
    
    if command -v git > /dev/null 2>&1; then
        GIT_VERSION=$(git --version | awk '{print $3}')
        print_info "Git الإصدار: $GIT_VERSION"
        print_pass "Git متوفر"
        
        # فحص إعدادات Git
        if git config --global user.name > /dev/null 2>&1; then
            GIT_USER=$(git config --global user.name)
            print_info "Git Username: $GIT_USER"
        else
            print_warning "Git username غير محدد" "قد يسبب مشاكل في النشر"
        fi
        
        if git config --global user.email > /dev/null 2>&1; then
            GIT_EMAIL=$(git config --global user.email)
            print_info "Git Email: $GIT_EMAIL"
        else
            print_warning "Git email غير محدد" "قد يسبب مشاكل في النشر"
        fi
    else
        print_fail "Git غير متوفر" "مطلوب لتثبيت المشروع"
    fi
}

# فحص CMake
check_cmake() {
    print_check "فحص CMake"
    
    if command -v cmake > /dev/null 2>&1; then
        CMAKE_VERSION=$(cmake --version | head -1 | awk '{print $3}')
        CMAKE_MAJOR=$(echo $CMAKE_VERSION | cut -d. -f1)
        
        print_info "CMake الإصدار: $CMAKE_VERSION"
        
        if [[ $CMAKE_MAJOR -ge 3 ]]; then
            print_pass "CMake مدعوم ($CMAKE_VERSION)"
        else
            print_fail "CMake قديم جداً" "مطلوب 3.16+"
        fi
    else
        print_warning "CMake غير متوفر" "سيتم تثبيته أثناء التثبيت"
    fi
}

# فحص أدوات التطوير
check_build_tools() {
    print_check "فحص أدوات التطوير"
    
    # فحص g++
    if command -v g++ > /dev/null 2>&1; then
        GCC_VERSION=$(g++ --version | head -1 | awk '{print $4}')
        print_info "GCC الإصدار: $GCC_VERSION"
        print_pass "GCC متوفر"
    else
        print_warning "GCC غير متوفر" "سيتم تثبيته أثناء التثبيت"
    fi
    
    # فحص make
    if command -v make > /dev/null 2>&1; then
        print_pass "make متوفر"
    else
        print_warning "make غير متوفر" "سيتم تثبيته أثناء التثبيت"
    fi
    
    # فحص pkg-config
    if command -v pkg-config > /dev/null 2>&1; then
        print_pass "pkg-config متوفر"
    else
        print_warning "pkg-config غير متوفر" "سيتم تثبيته أثناء التثبيت"
    fi
}

# فحص ROS 2 (إن كان مثبتاً)
check_ros2_installation() {
    print_check "فحص ROS 2 (إن كان مثبتاً)"
    
    if source /opt/ros/*/setup.bash 2>/dev/null; then
        ROS_VERSION=$(ros2 --version | head -1 | awk '{print $3}')
        print_info "ROS 2 الإصدار: $ROS_VERSION"
        
        if echo "$ROS_VERSION" | grep -q "humble"; then
            print_pass "ROS 2 Humble مثبت"
            
            # فحص rosdep
            if command -v rosdep > /dev/null 2>&1; then
                print_pass "rosdep متوفر"
                
                # فحص تحديث rosdep
                if rosdep update > /dev/null 2>&1; then
                    print_pass "rosdep محدّث"
                else
                    print_warning "مشكلة في تحديث rosdep"
                fi
            else
                print_warning "rosdep غير متوفر"
            fi
            
            # فحص colcon
            if command -v colcon > /dev/null 2>&1; then
                print_pass "colcon متوفر"
            else
                print_warning "colcon غير متوفر"
            fi
        else
            print_warning "نسخة ROS 2 قديمة" "مطلوب ROS 2 Humble"
        fi
    else
        print_info "ROS 2 غير مثبت" "سيتم تثبيته أثناء التثبيت"
    fi
}

# فحص Gazebo (إن كان مثبتاً)
check_gazebo_installation() {
    print_check "فحص Gazebo (إن كان مثبتاً)"
    
    if command -v gz > /dev/null 2>&1; then
        GAZEBO_VERSION=$(gz --version)
        print_info "Gazebo الإصدار: $GAZEBO_VERSION"
        
        if echo "$GAZEBO_VERSION" | grep -q "11"; then
            print_pass "Gazebo 11 مثبت"
        else
            print_warning "نسخة Gazebo قديمة" "مُوصى بـ Gazebo 11"
        fi
    else
        print_info "Gazebo غير مثبت" "سيتم تثبيته أثناء التثبيت"
    fi
}

# فحص المكتبات المتوفرة
check_libraries() {
    print_check "فحص المكتبات الأساسية"
    
    # فحص OpenCV
    if python3 -c "import cv2" 2>/dev/null; then
        OPENCV_VERSION=$(python3 -c "import cv2; print(cv2.__version__)" 2>/dev/null)
        print_info "OpenCV متوفر: $OPENCV_VERSION"
        print_pass "OpenCV جاهز"
    else
        print_info "OpenCV غير متوفر" "سيتم تثبيته أثناء التثبيت"
    fi
    
    # فحص NumPy
    if python3 -c "import numpy" 2>/dev/null; then
        NUMPY_VERSION=$(python3 -c "import numpy; print(numpy.__version__)" 2>/dev/null)
        print_info "NumPy متوفر: $NUMPY_VERSION"
        print_pass "NumPy جاهز"
    else
        print_info "NumPy غير متوفر" "سيتم تثبيته أثناء التثبيت"
    fi
    
    # فحص matplotlib
    if python3 -c "import matplotlib" 2>/dev/null; then
        print_pass "matplotlib متوفر"
    else
        print_info "matplotlib غير متوفر" "سيتم تثبيته أثناء التثبيت"
    fi
}

# فحص بيئة المستخدم
check_user_environment() {
    print_check "فحص بيئة المستخدم"
    
    # فحص صلاحيات الكتابة
    if [[ -w "$HOME" ]]; then
        print_pass "صلاحيات الكتابة في المجلد الرئيسي متوفرة"
    else
        print_fail "مشكلة في صلاحيات الكتابة" "تحقق من صلاحيات المجلد الرئيسي"
    fi
    
    # فحص sudo
    if sudo -n true 2>/dev/null; then
        print_pass "صلاحيات sudo متوفرة"
    else
        print_warning "صلاحيات sudo محدودة" "قد تحتاج لكلمة مرور أثناء التثبيت"
    fi
    
    # فحص متغيرات البيئة
    if [[ -n "$PATH" ]]; then
        print_pass "متغير PATH محدد"
    else
        print_fail "متغير PATH غير محدد" "مشكلة في بيئة النظام"
    fi
}

# فحص المنافذ المطلوبة
check_ports() {
    print_check "فحص المنافذ المطلوبة"
    
    # فحص منافذ ROS 2 الشائعة
    ROS_PORTS=(11311 8080 9090)
    
    for port in "${ROS_PORTS[@]}"; do
        if ! netstat -tuln 2>/dev/null | grep ":$port " > /dev/null; then
            print_info "المنفذ $port متوفر"
        else
            print_warning "المنفذ $port مستخدم" "قد يسبب تضارب في النظام"
        fi
    done
}

# فحص الذاكرة الافتراضية
check_swap() {
    print_check "فحص الذاكرة الافتراضية"
    
    if [[ -f /proc/swaps ]]; then
        SWAP_TOTAL=$(grep -v "Filename" /proc/swaps | awk '{sum += $3} END {print int(sum/1024/1024)}')
        
        if [[ $SWAP_TOTAL -gt 0 ]]; then
            print_info "حجم Swap: ${SWAP_TOTAL}GB"
            print_pass "الذاكرة الافتراضية متوفرة"
        else
            print_warning "لا توجد ذاكرة افتراضية" "مُوصى بـ 2GB للبناء الكبير"
        fi
    else
        print_warning "لا يمكن فحص الذاكرة الافتراضية"
    fi
}

# فحص الأداء
check_performance() {
    print_check "فحص مؤشرات الأداء"
    
    # فحص زمن تحميل الذاكرة
    LOAD_AVG=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | sed 's/,//')
    if (( $(echo "$LOAD_AVG < 2.0" | bc -l) )); then
        print_pass "حمل النظام منخفض (${LOAD_AVG})"
    else
        print_warning "حمل النظام مرتفع" "قد يؤثر على سرعة التثبيت"
    fi
    
    # فحص استهلاك الذاكرة الحالي
    if [[ -f /proc/meminfo ]]; then
        TOTAL_MEM=$(grep MemTotal /proc/meminfo | awk '{print $2}')
        FREE_MEM=$(grep MemFree /proc/meminfo | awk '{print $2}')
        USED_PERCENT=$(( (TOTAL_MEM - FREE_MEM) * 100 / TOTAL_MEM ))
        
        print_info "استهلاك الذاكرة: ${USED_PERCENT}%"
        
        if [[ $USED_PERCENT -lt 80 ]]; then
            print_pass "استهلاك الذاكرة طبيعي"
        else
            print_warning "استهلاك ذاكرة مرتفع" "قد يؤثر على الأداء"
        fi
    fi
}

# إنشاء تقرير ملخص
generate_summary() {
    echo ""
    echo -e "${PURPLE}======================================"
    echo -e "📊 تقرير فحص النظام"
    echo -e "======================================${NC}"
    echo ""
    
    echo -e "${BLUE}📈 إحصائيات الفحص:${NC}"
    echo -e "   المجموع: $TOTAL_CHECKS"
    echo -e "   نجح: $CHECKS_PASSED"
    echo -e "   تحذيرات: $WARNINGS"
    echo -e "   مشاكل: $ISSUES"
    echo ""
    
    if [[ $ISSUES -eq 0 ]]; then
        if [[ $WARNINGS -eq 0 ]]; then
            echo -e "${GREEN}🎉 النظام جاهز للتثبيت!"
            echo -e "${GREEN}✅ جميع المتطلبات متوفرة${NC}"
            echo -e "${BLUE}💡 يمكنك المتابعة بثقة${NC}"
        else
            echo -e "${YELLOW}⚠️  النظام جاهز مع تحذيرات"
            echo -e "${YELLOW}💡 يمكن التثبيت مع الحذر${NC}"
        fi
    else
        echo -e "${RED}❌ النظام غير جاهز للتثبيت"
        echo -e "${RED}🔧 يجب حل المشاكل أولاً${NC}"
    fi
    
    echo ""
    echo -e "${BLUE}📋 التوصيات:${NC}"
    
    if [[ $ISSUES -gt 0 ]]; then
        echo -e "   • حل المشاكل المذكورة أعلاه"
        echo -e "   • إعادة تشغيل جهاز الكمبيوتر"
        echo -e "   • تشغيل هذا الفحص مرة أخرى"
    fi
    
    if [[ $WARNINGS -gt 0 ]]; then
        echo -e "   • راجع التحذيرات في التقرير"
        echo -e "   • تأكد من مواصفات الجهاز"
    fi
    
    if [[ $TOTAL_MEM -lt 4096 ]]; then
        echo -e "   • زيادة الذاكرة إلى 4GB على الأقل"
    fi
    
    if [[ $AVAILABLE_SPACE -lt 10 ]]; then
        echo -e "   • زيادة مساحة القرص إلى 10GB على الأقل"
    fi
    
    echo ""
    echo -e "${BLUE}🚀 للبدء في التثبيت:${NC}"
    echo -e "   chmod +x install-drone-sim.sh"
    echo -e "   ./install-drone-sim.sh"
    echo ""
    
    return $ISSUES
}

# الوظيفة الرئيسية
main() {
    print_header
    
    # تشغيل جميع الفحوصات
    check_operating_system
    check_processor
    check_memory
    check_disk_space
    check_internet
    check_python
    check_git
    check_cmake
    check_build_tools
    check_ros2_installation
    check_gazebo_installation
    check_libraries
    check_user_environment
    check_ports
    check_swap
    check_performance
    
    # إنشاء التقرير النهائي
    generate_summary
}

# التحقق من المعاملات
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi