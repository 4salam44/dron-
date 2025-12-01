#!/bin/bash

################################################################################
# 🚀 Drone Simulator - Quick Start Script
# سكريبت البدء السريع لمحاكي الدرون
# Version: 1.0.0
# Date: 2025-11-05
################################################################################

set -e

# الألوان
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# رموز للمستخدم
ROTOR='🚁'
ROCKET='🚀'
CHECK='✅'
CROSS='❌'
WARNING='⚠️'
INFO='ℹ️'

print_banner() {
    echo -e "${PURPLE}"
    echo "  ┌─────────────────────────────────────────────────────────────┐"
    echo "  │                                                             │"
    echo "  │          🚁 DRONE SIMULATOR - البدء السريع 🚁           │"
    echo "  │                                                             │"
    echo "  │              نظام شامل لمحاكاة الدرونات                  │"
    echo "  │                                                             │"
    echo "  └─────────────────────────────────────────────────────────────┘"
    echo -e "${NC}"
    echo ""
}

print_step() {
    echo -e "${CYAN}➤ $1${NC}"
}

print_success() {
    echo -e "${GREEN}${CHECK} $1${NC}"
}

print_error() {
    echo -e "${RED}${CROSS} $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}${WARNING} $1${NC}"
}

print_info() {
    echo -e "${BLUE}${INFO} $1${NC}"
}

show_menu() {
    echo -e "${YELLOW}🎯 اختر العملية:${NC}"
    echo ""
    echo -e "${GREEN}1. تثبيت النظام${NC}           # تثبيت شامل كامل"
    echo -e "${GREEN}2. فحص النظام${NC}           # فحص المتطلبات والتكوين"
    echo -e "${GREEN}3. بدء المحاكي${NC}          # تشغيل المحاكي"
    echo -e "${GREEN}4. إيقاف المحاكي${NC}         # إيقاف المحاكي"
    echo -e "${GREEN}5. واجهة الويب${NC}           # فتح لوحة التحكم"
    echo -e "${GREEN}6. اختبار النظام${NC}         # اختبار شامل"
    echo -e "${GREEN}7. عرض الحالة${NC}           # حالة النظام والموارد"
    echo -e "${GREEN}8. عرض السجلات${NC}          # سجلات النظام والأحداث"
    echo -e "${GREEN}9. النسخ الاحتياطية${NC}      # إنشاء/استعادة نسخ"
    echo -e "${RED}0. خروج${NC}                    # إنهاء البرنامج"
    echo ""
}

# فحص توفر الأوامر
check_commands() {
    local commands=("python3" "curl" "git")
    local missing=()
    
    for cmd in "${commands[@]}"; do
        if ! command -v $cmd > /dev/null 2>&1; then
            missing+=("$cmd")
        fi
    done
    
    if [[ ${#missing[@]} -gt 0 ]]; then
        print_error "الأوامر التالية مفقودة: ${missing[*]}"
        print_info "تأكد من تثبيت Python 3, curl, git"
        return 1
    fi
    
    return 0
}

# تثبيت النظام
install_system() {
    print_step "تثبيت النظام الشامل..."
    
    if [[ ! -f "install-drone-sim.sh" ]]; then
        print_error "ملف التثبيت غير موجود"
        print_info "تأكد من وجود install-drone-sim.sh"
        return 1
    fi
    
    chmod +x install-drone-sim.sh
    ./install-drone-sim.sh
}

# فحص النظام
check_system() {
    print_step "فحص نظام المحاكي..."
    
    if [[ ! -f "check-system.sh" ]]; then
        print_error "ملف فحص النظام غير موجود"
        return 1
    fi
    
    chmod +x check-system.sh
    ./check-system.sh
}

# بدء المحاكي
start_simulator() {
    print_step "بدء تشغيل المحاكي..."
    
    local sim_script="$HOME/drone-simulator/drone-sim"
    
    if [[ -f "$sim_script" ]]; then
        "$sim_script" start
    else
        print_warning "سكريبت المحاكي غير موجود"
        print_info "هل تريد استخدام النسخة المتقدمة؟ (y/N)"
        read -r response
        
        if [[ $response =~ ^[Yy]$ ]]; then
            if [[ -f "scripts/drone-sim-v2.sh" ]]; then
                chmod +x scripts/drone-sim-v2.sh
                ./scripts/drone-sim-v2.sh start
            else
                print_error "ملف النسخة المتقدمة غير موجود"
            fi
        else
            print_info "جاري محاولة تشغيل المحاكي يدوياً..."
            # محاولة تشغيل عام
            bash -c 'source ~/.bashrc && drone-sim start 2>/dev/null || { echo "المحاكي غير مثبت"; exit 1; }'
        fi
    fi
}

# إيقاف المحاكي
stop_simulator() {
    print_step "إيقاف المحاكي..."
    
    local sim_script="$HOME/drone-simulator/drone-sim"
    
    if [[ -f "$sim_script" ]]; then
        "$sim_script" stop
    else
        # محاولة إيقاف عام
        pkill -f "drone\|gazebo\|ros2.*launch" 2>/dev/null || true
        print_info "تم إيقاف العمليات المرتبطة بالمحاكي"
    fi
}

# واجهة الويب
open_web() {
    print_step "تشغيل واجهة الويب..."
    
    if [[ -f "web/run-server.sh" ]]; then
        chmod +x web/run-server.sh
        ./web/run-server.sh
    elif [[ -f "web/server.py" ]]; then
        python3 web/server.py
    else
        print_error "ملفات واجهة الويب غير موجودة"
        print_info "تأكد من تثبيت النظام بالكامل"
    fi
}

# اختبار النظام
test_system() {
    print_step "اختبار النظام..."
    
    local sim_script="$HOME/drone-simulator/drone-sim"
    
    if [[ -f "$sim_script" ]]; then
        "$sim_script" test
    elif [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh test
    else
        print_error "ملفات اختبار النظام غير موجودة"
    fi
}

# عرض الحالة
show_status() {
    print_step "عرض حالة النظام..."
    
    local sim_script="$HOME/drone-simulator/drone-sim"
    
    if [[ -f "$sim_script" ]]; then
        "$sim_script" status
    elif [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh status
        ./scripts/drone-sim-v2.sh detailed_status
    else
        print_info "جاري فحص حالة النظام يدوياً..."
        
        # فحص ROS 2
        if ps aux | grep -v grep | grep ros > /dev/null; then
            print_success "ROS 2: يعمل"
        else
            print_info "ROS 2: متوقف"
        fi
        
        # فحص Gazebo
        if ps aux | grep -v grep | grep gazebo > /dev/null; then
            print_success "Gazebo: يعمل"
        else
            print_info "Gazebo: متوقف"
        fi
        
        # عرض استخدام الموارد
        print_info "استخدام الذاكرة:"
        free -h | grep Mem | awk '{print "  " $3 "/" $2 " (" int($3/$2*100) "%)"}'
        
        print_info "استخدام القرص:"
        df -h / | tail -1 | awk '{print "  " $3 "/" $2 " (" $5 ")"}'
    fi
}

# عرض السجلات
show_logs() {
    print_step "عرض سجلات النظام..."
    
    local sim_script="$HOME/drone-simulator/drone-sim"
    
    if [[ -f "$sim_script" ]]; then
        "$sim_script" logs
    elif [[ -f "scripts/drone-sim-v2.sh" ]]; then
        chmod +x scripts/drone-sim-v2.sh
        ./scripts/drone-sim-v2.sh logs
    else
        # عرض السجلات يدوياً
        local log_file="$HOME/drone-simulator/logs/drone-sim.log"
        
        if [[ -f "$log_file" ]]; then
            echo -e "${BLUE}آخر 20 سطر من السجلات:${NC}"
            tail -20 "$log_file"
        else
            print_warning "ملف السجلات غير موجود"
            print_info "تأكد من تشغيل المحاكي مرة واحدة على الأقل"
        fi
    fi
}

# إدارة النسخ الاحتياطية
backup_menu() {
    echo -e "${YELLOW}إدارة النسخ الاحتياطية:${NC}"
    echo ""
    echo -e "${GREEN}1. إنشاء نسخة احتياطية${NC}"
    echo -e "${GREEN}2. استعادة نسخة${NC}"
    echo -e "${GREEN}3. عرض النسخ المتاحة${NC}"
    echo -e "${GREEN}4. حذف نسخ قديمة${NC}"
    echo -e "${RED}0. رجوع${NC}"
    echo ""
    
    read -p "اختر العملية (0-4): " backup_choice
    
    case $backup_choice in
        1)
            if [[ -f "scripts/drone-sim-v2.sh" ]]; then
                chmod +x scripts/drone-sim-v2.sh
                ./scripts/drone-sim-v2.sh backup
            else
                print_error "أداة النسخ الاحتياطية غير متوفرة"
            fi
            ;;
        2)
            if [[ -f "scripts/drone-sim-v2.sh" ]]; then
                chmod +x scripts/drone-sim-v2.sh
                ./scripts/drone-sim-v2.sh restore
            else
                print_error "أداة النسخ الاحتياطية غير متوفرة"
            fi
            ;;
        3)
            print_step "النسخ المتاحة:"
            local backup_dir="$HOME/drone-simulator/backups"
            if [[ -d "$backup_dir" ]]; then
                ls -la "$backup_dir"/*.tar.gz 2>/dev/null || echo "لا توجد نسخ"
            else
                print_info "لا توجد مجلد نسخ احتياطية"
            fi
            ;;
        4)
            print_warning "هذه العملية غير متوفرة حالياً"
            ;;
        0)
            return
            ;;
        *)
            print_error "اختيار غير صحيح"
            ;;
    esac
}

# إدارة النسخ الاحتياطية العامة
manage_backups() {
    while true; do
        backup_menu
        echo ""
        read -p "اضغط Enter للعودة للقائمة الرئيسية، أو q للخروج: " response
        if [[ "$response" == "q" ]]; then
            exit 0
        fi
    done
}

# عرض المساعدة
show_help() {
    echo -e "${BLUE}📖 المساعدة - محاكي الدرون${NC}"
    echo ""
    echo -e "${YELLOW}الملفات المطلوبة:${NC}"
    echo -e "  • install-drone-sim.sh    - المثبت الرئيسي"
    echo -e "  • check-system.sh         - فحص النظام"
    echo -e "  • setup.sh                - الإعداد السريع"
    echo -e "  • scripts/drone-sim-v2.sh - الأداة المتقدمة"
    echo -e "  • web/dashboard.html      - واجهة الويب"
    echo ""
    echo -e "${YELLOW}مسارات النظام:${NC}"
    echo -e "  • تثبيت: $HOME/drone-simulator/"
    echo -e "  • تكوين: $HOME/.config/drone-simulator/"
    echo -e "  • سجلات: $HOME/drone-simulator/logs/"
    echo ""
    echo -e "${YELLOW}أوامر مباشرة:${NC}"
    echo -e "  drone-sim start/stop/status/test"
    echo -e "  drone-sim-v2 backup/clean/web"
    echo ""
    echo -e "${YELLOW}مشاكل شائعة:${NC}"
    echo -e "  • تأكد من Ubuntu 20.04/22.04"
    echo -e "   • تأكد من 5GB مساحة فارغة"
    echo -e "  • تأكد من الاتصال بالإنترنت"
    echo -e "  • استخدم sudo إذا طُلب ذلك"
    echo ""
}

# التحقق من وجود الملفات
check_files() {
    print_step "فحص وجود الملفات المطلوبة..."
    
    local files=("install-drone-sim.sh" "check-system.sh" "setup.sh")
    local missing=()
    
    for file in "${files[@]}"; do
        if [[ ! -f "$file" ]]; then
            missing+=("$file")
        fi
    done
    
    if [[ ${#missing[@]} -gt 0 ]]; then
        print_error "الملفات التالية مفقودة: ${missing[*]}"
        print_info "تأكد من وجود جميع ملفات الحزمة"
        return 1
    fi
    
    print_success "جميع الملفات المطلوبة موجودة"
    return 0
}

# الدالة الرئيسية
main() {
    clear
    print_banner
    
    # فحص المتطلبات الأساسية
    if ! check_commands; then
        print_error "فشل في فحص الأوامر الأساسية"
        exit 1
    fi
    
    # فحص وجود الملفات (اختياري للتشغيل)
    check_files || print_warning "بعض الملفات مفقودة، قد لا تعمل جميع العمليات"
    
    while true; do
        show_menu
        
        read -p "اختر رقم العملية (0-9): " choice
        
        case $choice in
            1)
                install_system
                ;;
            2)
                check_system
                ;;
            3)
                start_simulator
                ;;
            4)
                stop_simulator
                ;;
            5)
                open_web
                ;;
            6)
                test_system
                ;;
            7)
                show_status
                ;;
            8)
                show_logs
                ;;
            9)
                manage_backups
                ;;
            0)
                print_info "شكراً لاستخدام محاكي الدرون! 🎉"
                exit 0
                ;;
            h|help|"")
                show_help
                ;;
            *)
                print_error "اختيار غير صحيح"
                ;;
        esac
        
        echo ""
        read -p "اضغط Enter للمتابعة أو Ctrl+C للخروج..."
        clear
        print_banner
    done
}

# التحقق من المعاملات
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi