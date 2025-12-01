#!/bin/bash

################################################################################
# 🚀 Quick Setup Script - إعداد سريع
# Drone Simulator Quick Setup and Verification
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
NC='\033[0m'

# متغيرات الإعداد
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALLER_NAME="install-drone-sim.sh"
CHECKER_NAME="check-system.sh"
CONFIG_NAME="drone-sim-config.yaml"

# الطباعة المساعدة
print_header() {
    echo -e "${PURPLE}======================================"
    echo -e "🚀 Drone Simulator - الإعداد السريع"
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

# فحص الملفات المطلوبة
check_files() {
    print_info "فحص الملفات المطلوبة..."
    
    local missing_files=()
    
    if [[ ! -f "$INSTALLER_NAME" ]]; then
        missing_files+=("$INSTALLER_NAME")
    fi
    
    if [[ ! -f "$CHECKER_NAME" ]]; then
        missing_files+=("$CHECKER_NAME")
    fi
    
    if [[ ! -f "$CONFIG_NAME" ]]; then
        missing_files+=("$CONFIG_NAME")
    fi
    
    if [[ ${#missing_files[@]} -gt 0 ]]; then
        print_error "الملفات التالية مفقودة:"
        for file in "${missing_files[@]}"; do
            echo -e "${RED}   • $file${NC}"
        done
        echo ""
        print_error "تأكد من وجود جميع الملفات في نفس المجلد"
        return 1
    fi
    
    print_success "جميع الملفات موجودة"
}

# منح صلاحيات التنفيذ
set_permissions() {
    print_info "منح صلاحيات التنفيذ..."
    
    chmod +x "$INSTALLER_NAME" 2>/dev/null || print_warning "لا يمكن منح صلاحيات التنفيذ لـ $INSTALLER_NAME"
    chmod +x "$CHECKER_NAME" 2>/dev/null || print_warning "لا يمكن منح صلاحيات التنفيذ لـ $CHECKER_NAME"
    
    print_success "تم منح الصلاحيات"
}

# فحص المتطلبات الأساسية
quick_requirements_check() {
    print_info "فحص المتطلبات الأساسية..."
    
    # فحص نظام التشغيل
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        if [[ "$ID" == "ubuntu" ]] && [[ "$VERSION_ID" == "20.04" || "$VERSION_ID" == "22.04" ]]; then
            print_success "نظام التشغيل مدعوم ($NAME $VERSION_ID)"
        else
            print_warning "نظام التشغيل قد لا يكون مدعوماً ($NAME $VERSION_ID)"
        fi
    fi
    
    # فحص مساحة القرص
    available_space=$(df / | tail -1 | awk '{print int($4/1024/1024)}')
    if [[ $available_space -ge 5 ]]; then
        print_success "مساحة القرص كافية (${available_space}GB)"
    else
        print_warning "مساحة القرص قليلة (${available_space}GB)"
    fi
    
    # فحص الذاكرة
    if [[ -f /proc/meminfo ]]; then
        total_mem=$(grep MemTotal /proc/meminfo | awk '{print int($2/1024)}')
        if [[ $total_mem -ge 2048 ]]; then
            print_success "الذاكرة كافية (${total_mem}MB)"
        else
            print_warning "الذاكرة قليلة (${total_mem}MB)"
        fi
    fi
    
    # فحص صلاحيات sudo
    if sudo -n true 2>/dev/null; then
        print_success "صلاحيات sudo متوفرة"
    else
        print_warning "صلاحيات sudo محدودة - قد تحتاج لكلمة مرور"
    fi
}

# عرض خيارات التثبيت
show_options() {
    echo -e "${BLUE}🎯 خيارات التثبيت:${NC}"
    echo ""
    echo -e "${GREEN}1. تثبيت شامل كامل${NC}"
    echo -e "   • تثبيت ROS 2 Humble"
    echo -e "   • تثبيت Gazebo 11"
    echo -e "   • تثبيت جميع المكتبات"
    echo -e "   • إعداد بيئة العمل"
    echo -e "   • إنشاء أدوات الإدارة"
    echo ""
    echo -e "${YELLOW}2. فحص النظام فقط${NC}"
    echo -e "   • فحص المتطلبات"
    echo -e "   • عرض تقرير مفصل"
    echo -e "   • لا يتم التثبيت"
    echo ""
    echo -e "${BLUE}3. عرض المساعدة${NC}"
    echo -e "   • دليل الاستخدام"
    echo -e "   • حل المشاكل الشائعة"
    echo ""
}

# تشغيل فحص النظام
run_system_check() {
    print_info "تشغيل فحص النظام المفصل..."
    echo ""
    
    if [[ -f "$CHECKER_NAME" ]]; then
        ./"$CHECKER_NAME"
    else
        print_error "ملف فحص النظام غير موجود"
        return 1
    fi
}

# تشغيل التثبيت الشامل
run_full_installation() {
    print_info "بدء التثبيت الشامل..."
    echo ""
    
    if [[ -f "$INSTALLER_NAME" ]]; then
        print_warning "سيتم تثبيت ROS 2 و Gazebo والمكتبات"
        print_warning "هذا قد يستغرق 30-60 دقيقة"
        print_warning "تأكد من الاتصال بالإنترنت"
        echo ""
        
        read -p "هل تريد المتابعة؟ (y/N): " confirm
        if [[ $confirm =~ ^[Yy]$ ]]; then
            ./"$INSTALLER_NAME"
        else
            print_info "تم إلغاء التثبيت"
        fi
    else
        print_error "ملف التثبيت غير موجود"
        return 1
    fi
}

# عرض المساعدة
show_help() {
    echo -e "${BLUE}📖 دليل الاستخدام - محاكي الدرون${NC}"
    echo ""
    echo -e "${YELLOW}الاستخدام:${NC}"
    echo -e "  $0                    # عرض خيارات التثبيت"
    echo -e "  $0 install            # تثبيت شامل"
    echo -e "  $0 check              # فحص النظام"
    echo -e "  $0 help               # عرض هذه المساعدة"
    echo ""
    echo -e "${YELLOW}خطوات التثبيت:${NC}"
    echo -e "1. فحص النظام: $0 check"
    echo -e "2. تثبيت شامل: $0 install"
    echo -e "3. إعادة تحميل البيئة: source ~/.bashrc"
    echo -e "4. اختبار النظام: drone-sim test"
    echo -e "5. بدء المحاكي: drone-sim start"
    echo ""
    echo -e "${YELLOW}أوامر إدارة المحاكي:${NC}"
    echo -e "  drone-sim start   - بدء تشغيل المحاكي"
    echo -e "  drone-sim stop    - إيقاف المحاكي"
    echo -e "  drone-sim status  - فحص حالة المحاكي"
    echo -e "  drone-sim test    - اختبار النظام"
    echo -e "  drone-sim logs    - عرض السجلات"
    echo -e "  drone-sim help    - عرض المساعدة"
    echo ""
    echo -e "${YELLOW}حل المشاكل الشائعة:${NC}"
    echo -e "• تأكد من تثبيت Ubuntu 20.04 أو 22.04"
    echo -e "• تأكد من توفر 5GB مساحة فارغة"
    echo -e "• تأكد من الاتصال بالإنترنت"
    echo -e "• استخدم sudo إذا طُلب ذلك"
    echo -e "• راجع السجلات: drone-sim logs"
    echo ""
    echo -e "${BLUE}📞 للمساعدة:${NC}"
    echo -e "• فحص النظام المفصل: ./check-system.sh"
    echo -e "• عرض تقرير الأخطاء: drone-sim status"
    echo -e "• إعادة تشغيل المحاكي: drone-sim stop && drone-sim start"
    echo ""
}

# رسالة الترحيب
show_welcome() {
    echo -e "${PURPLE}🚁 مرحباً بك في محاكي الدرون!${NC}"
    echo ""
    echo -e "${BLUE}📦 هذا الحزمة تحتوي على:${NC}"
    echo -e "   • تثبيت تلقائي ل ROS 2 Humble"
    echo -e "   • تثبيت تلقائي لـ Gazebo 11"
    echo -e "   • تثبيت مكتبات Python المطلوبة"
    echo -e "   • إعداد بيئة العمل الكاملة"
    echo -e "   • أدوات إدارة بسيطة"
    echo ""
    echo -e "${YELLOW}⏰ وقت التثبيت المتوقع: 30-60 دقيقة${NC}"
    echo ""
}

# الوظيفة الرئيسية
main() {
    local action="${1:-interactive}"
    
    case "$action" in
        install|start|full)
            show_welcome
            if check_files && set_permissions; then
                run_full_installation
            fi
            ;;
        check|test|system)
            show_welcome
            if check_files; then
                run_system_check
            fi
            ;;
        help|--help|-h|"")
            show_help
            ;;
        interactive)
            show_welcome
            if ! check_files; then
                return 1
            fi
            
            set_permissions
            quick_requirements_check
            
            echo ""
            show_options
            
            while true; do
                read -p "اختر رقم العملية (1-3، أو q للخروج): " choice
                case $choice in
                    1)
                        run_full_installation
                        break
                        ;;
                    2)
                        run_system_check
                        break
                        ;;
                    3)
                        show_help
                        break
                        ;;
                    q|Q)
                        print_info "تم الإلغاء"
                        break
                        ;;
                    *)
                        print_error "اختيار غير صحيح. استخدم 1، 2، 3، أو q"
                        ;;
                esac
            done
            ;;
        *)
            print_error "خيار غير معروف: $action"
            echo ""
            show_help
            return 1
            ;;
    esac
}

# التحقق من المعاملات
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi