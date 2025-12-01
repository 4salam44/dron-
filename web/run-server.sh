#!/bin/bash

################################################################################
# 🚀 Drone Simulator Web Server Launcher
# مشغل خادم الويب لمحاكي الدرون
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
NC='\033[0m'

# المسارات
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WEB_DIR="$SCRIPT_DIR/../web"
SERVER_SCRIPT="$WEB_DIR/server.py"

# دوال الطباعة
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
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

# فحص المتطلبات
check_requirements() {
    print_info "فحص متطلبات الخادم..."
    
    # فحص Python 3
    if ! command -v python3 > /dev/null 2>&1; then
        print_error "Python 3 غير متوفر"
        return 1
    fi
    
    local python_version=$(python3 --version | awk '{print $2}')
    print_info "Python الإصدار: $python_version"
    
    # فحص وجود خادم الويب
    if [[ ! -f "$SERVER_SCRIPT" ]]; then
        print_error "ملف خادم الويب غير موجود: $SERVER_SCRIPT"
        return 1
    fi
    
    print_success "جميع المتطلبات متوفرة"
    return 0
}

# عرض المساعدة
show_help() {
    echo -e "${PURPLE}======================================"
    echo -e "🌐 مشغل خادم الويب - محاكي الدرون"
    echo -e "======================================${NC}"
    echo ""
    echo -e "${YELLOW}الاستخدام:${NC}"
    echo -e "  $0                    # تشغيل الخادم افتراضياً"
    echo -e "  $0 --port 8080        # تغيير المنفذ"
    echo -e "  $0 --host 0.0.0.0     # تغيير المضيف"
    echo -e "  $0 --debug            # تشغيل وضع التطوير"
    echo -e "  $0 --help             # عرض هذه المساعدة"
    echo ""
    echo -e "${YELLOW}مثال:${NC}"
    echo -e "  $0 --port 3000 --debug"
    echo ""
}

# تشغيل الخادم
start_server() {
    local port=${1:-8080}
    local host=${2:-localhost}
    local debug=${3:-false}
    
    print_info "بدء خادم الويب..."
    print_info "🔗 العنوان: http://${host}:${port}"
    print_info "📁 مجلد الويب: $WEB_DIR"
    print_info "🐍 خادم Python: $SERVER_SCRIPT"
    echo ""
    
    if [[ "$debug" == "true" ]]; then
        print_info "🔧 وضع التطوير مفعّل"
    fi
    
    print_info "اضغط Ctrl+C للإيقاف"
    echo "========================================"
    
    # تشغيل الخادم
    cd "$WEB_DIR"
    
    if [[ "$debug" == "true" ]]; then
        python3 "$SERVER_SCRIPT" --port "$port" --host "$host" --debug
    else
        python3 "$SERVER_SCRIPT" --port "$port" --host "$host"
    fi
}

# الدالة الرئيسية
main() {
    local port="8080"
    local host="localhost"
    local debug="false"
    
    # تحليل المعاملات
    while [[ $# -gt 0 ]]; do
        case $1 in
            --port)
                port="$2"
                shift 2
                ;;
            --host)
                host="$2"
                shift 2
                ;;
            --debug)
                debug="true"
                shift
                ;;
            --help|-h|"")
                show_help
                exit 0
                ;;
            *)
                print_error "معامل غير معروف: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # فحص المتطلبات
    if ! check_requirements; then
        print_error "فشل في فحص المتطلبات"
        exit 1
    fi
    
    # تشغيل الخادم
    start_server "$port" "$host" "$debug"
}

# التحقق من المعاملات
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi