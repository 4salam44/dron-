#!/usr/bin/env python3
"""
🚀 Web Server for Drone Simulator Dashboard
خادم ويب لعرض لوحة تحكم محاكي الدرون
Version: 1.0.0
Date: 2025-11-05
"""

import os
import sys
import json
import threading
import time
from http.server import HTTPServer, SimpleHTTPRequestHandler
from socketserver import ThreadingMixIn
from urllib.parse import urlparse, parse_qs
import subprocess

class DroneSimHTTPRequestHandler(SimpleHTTPRequestHandler):
    """معالج HTTP مخصص لمحاكي الدرون"""
    
    # تعيين دليل الويب
    web_dir = os.path.dirname(os.path.abspath(__file__))
    
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=self.web_dir, **kwargs)
    
    def end_headers(self):
        # إضافة headers للتعامل مع AJAX
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        super().end_headers()
    
    def do_OPTIONS(self):
        """معالجة طلبات OPTIONS لCORS"""
        self.send_response(200)
        self.end_headers()
    
    def do_POST(self):
        """معالجة طلبات POST للAPI"""
        content_length = int(self.headers['Content-Length'])
        post_data = self.rfile.read(content_length)
        
        try:
            # تحليل البيانات
            data = json.loads(post_data.decode('utf-8'))
            action = data.get('action')
            
            # معالجة الطلبات
            if action == 'start_simulator':
                result = self.start_simulator()
            elif action == 'stop_simulator':
                result = self.stop_simulator()
            elif action == 'restart_simulator':
                result = self.restart_simulator()
            elif action == 'test_system':
                result = self.test_system()
            elif action == 'get_status':
                result = self.get_system_status()
            elif action == 'get_logs':
                result = self.get_logs()
            elif action == 'set_flight_mode':
                mode = data.get('mode')
                result = self.set_flight_mode(mode)
            else:
                result = {'success': False, 'message': 'إجراء غير معروف'}
            
            # إرسال الرد
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            self.wfile.write(json.dumps(result, ensure_ascii=False).encode('utf-8'))
            
        except Exception as e:
            error_result = {'success': False, 'message': f'خطأ: {str(e)}'}
            self.send_response(500)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            self.wfile.write(json.dumps(error_result).encode('utf-8'))
    
    def start_simulator(self):
        """بدء تشغيل المحاكي"""
        try:
            # محاكاة بدء المحاكي
            # في التطبيق الحقيقي، سيتم تنفيذ: os.system('drone-sim start')
            
            # تأكد من وجود سكريبت الإدارة
            sim_script = os.path.expanduser('~/drone-simulator/drone-sim')
            
            if os.path.exists(sim_script):
                result = subprocess.run([sim_script, 'start'], capture_output=True, text=True, timeout=30)
                if result.returncode == 0:
                    return {'success': True, 'message': 'تم بدء المحاكي بنجاح'}
                else:
                    return {'success': False, 'message': f'خطأ في بدء المحاكي: {result.stderr}'}
            else:
                return {'success': False, 'message': 'سكريبت المحاكي غير موجود'}
                
        except Exception as e:
            return {'success': False, 'message': f'خطأ: {str(e)}'}
    
    def stop_simulator(self):
        """إيقاف المحاكي"""
        try:
            sim_script = os.path.expanduser('~/drone-simulator/drone-sim')
            
            if os.path.exists(sim_script):
                result = subprocess.run([sim_script, 'stop'], capture_output=True, text=True, timeout=30)
                if result.returncode == 0:
                    return {'success': True, 'message': 'تم إيقاف المحاكي بنجاح'}
                else:
                    return {'success': False, 'message': f'خطأ في إيقاف المحاكي: {result.stderr}'}
            else:
                return {'success': False, 'message': 'سكريبت المحاكي غير موجود'}
                
        except Exception as e:
            return {'success': False, 'message': f'خطأ: {str(e)}'}
    
    def restart_simulator(self):
        """إعادة تشغيل المحاكي"""
        try:
            sim_script = os.path.expanduser('~/drone-simulator/drone-sim')
            
            if os.path.exists(sim_script):
                # إيقاف ثم بدء
                stop_result = subprocess.run([sim_script, 'stop'], capture_output=True, text=True, timeout=15)
                if stop_result.returncode == 0:
                    time.sleep(2)  # انتظار قصير
                    start_result = subprocess.run([sim_script, 'start'], capture_output=True, text=True, timeout=30)
                    if start_result.returncode == 0:
                        return {'success': True, 'message': 'تم إعادة تشغيل المحاكي بنجاح'}
                    else:
                        return {'success': False, 'message': f'خطأ في بدء المحاكي: {start_result.stderr}'}
                else:
                    return {'success': False, 'message': f'خطأ في إيقاف المحاكي: {stop_result.stderr}'}
            else:
                return {'success': False, 'message': 'سكريبت المحاكي غير موجود'}
                
        except Exception as e:
            return {'success': False, 'message': f'خطأ: {str(e)}'}
    
    def test_system(self):
        """اختبار النظام"""
        try:
            sim_script = os.path.expanduser('~/drone-simulator/drone-sim')
            
            if os.path.exists(sim_script):
                result = subprocess.run([sim_script, 'test'], capture_output=True, text=True, timeout=60)
                if result.returncode == 0:
                    return {'success': True, 'message': 'نجحت جميع اختبارات النظام', 'output': result.stdout}
                else:
                    return {'success': False, 'message': f'فشل في اختبار النظام: {result.stderr}', 'output': result.stdout}
            else:
                # اختبار النظام يدوياً
                return self.manual_system_test()
                
        except Exception as e:
            return {'success': False, 'message': f'خطأ: {str(e)}'}
    
    def manual_system_test(self):
        """اختبار النظام يدوياً"""
        tests = {
            'python': {'name': 'Python', 'result': self.check_python()},
            'ros2': {'name': 'ROS 2', 'result': self.check_ros2()},
            'gazebo': {'name': 'Gazebo', 'result': self.check_gazebo()},
            'opencv': {'name': 'OpenCV', 'result': self.check_opencv()},
            'ultralytics': {'name': 'Ultralytics', 'result': self.check_ultralytics()}
        }
        
        passed = sum(1 for test in tests.values() if test['result'])
        total = len(tests)
        
        message = f'اختبار النظام: {passed}/{total} نجح'
        
        return {
            'success': passed == total,
            'message': message,
            'details': tests,
            'output': f'النتائج: {passed} نجح، {total-passed} فشل من أصل {total}'
        }
    
    def get_system_status(self):
        """الحصول على حالة النظام"""
        try:
            # فحص العمليات
            ros_processes = self.check_processes(['ros2', 'rclpy'])
            gazebo_processes = self.check_processes(['gzserver', 'gzclient'])
            
            # فحص استخدام الموارد
            cpu_usage = self.get_cpu_usage()
            memory_usage = self.get_memory_usage()
            disk_usage = self.get_disk_usage()
            
            # فحص حالة ROS 2
            ros_topics = self.get_ros_topics()
            
            status = {
                'simulator': len(ros_processes) > 0 or len(gazebo_processes) > 0,
                'ros2': len(ros_processes) > 0,
                'gazebo': len(gazebo_processes) > 0,
                'vision': True,  # محاكاة
                'uptime': self.get_uptime(),
                'resources': {
                    'cpu': cpu_usage,
                    'memory': memory_usage,
                    'disk': disk_usage
                },
                'ros2_stats': {
                    'topics': len(ros_topics) if ros_topics else 0,
                    'nodes': len(ros_processes)
                }
            }
            
            return {'success': True, 'status': status}
            
        except Exception as e:
            return {'success': False, 'message': f'خطأ في فحص الحالة: {str(e)}'}
    
    def get_logs(self):
        """الحصول على السجلات"""
        try:
            log_file = os.path.expanduser('~/drone-simulator/logs/drone-sim.log')
            
            if os.path.exists(log_file):
                with open(log_file, 'r', encoding='utf-8') as f:
                    lines = f.readlines()
                    # إرجاع آخر 50 سطر
                    recent_logs = lines[-50:] if len(lines) > 50 else lines
                    return {'success': True, 'logs': recent_logs}
            else:
                return {'success': True, 'logs': ['لا توجد سجلات متاحة']}
                
        except Exception as e:
            return {'success': False, 'message': f'خطأ في قراءة السجلات: {str(e)}'}
    
    def set_flight_mode(self, mode):
        """تعيين وضع الطيران"""
        valid_modes = ['manual', 'autonomous', 'follow', 'lock', 'land']
        
        if mode not in valid_modes:
            return {'success': False, 'message': f'وضع طيران غير صحيح. الأوضاع المتاحة: {valid_modes}'}
        
        try:
            # محاكاة إرسال أمر تغيير وضع الطيران
            return {'success': True, 'message': f'تم تغيير وضع الطيران إلى: {mode}'}
            
        except Exception as e:
            return {'success': False, 'message': f'خطأ في تغيير وضع الطيران: {str(e)}'}
    
    # دوال الفحص المساعدة
    def check_python(self):
        """فحص Python"""
        try:
            import sys
            return sys.version_info >= (3, 8)
        except:
            return False
    
    def check_ros2(self):
        """فحص ROS 2"""
        try:
            result = subprocess.run(['which', 'ros2'], capture_output=True, text=True, timeout=5)
            return result.returncode == 0
        except:
            return False
    
    def check_gazebo(self):
        """فحص Gazebo"""
        try:
            result = subprocess.run(['which', 'gz'], capture_output=True, text=True, timeout=5)
            return result.returncode == 0
        except:
            return False
    
    def check_opencv(self):
        """فحص OpenCV"""
        try:
            import cv2
            return True
        except:
            return False
    
    def check_ultralytics(self):
        """فحص Ultralytics"""
        try:
            import ultralytics
            return True
        except:
            return False
    
    def check_processes(self, keywords):
        """فحص العمليات النشطة"""
        try:
            result = subprocess.run(['pgrep', '-f', '|'.join(keywords)], 
                                  capture_output=True, text=True, timeout=5)
            return result.stdout.strip().split('\n') if result.stdout.strip() else []
        except:
            return []
    
    def get_cpu_usage(self):
        """الحصول على استخدام المعالج"""
        try:
            result = subprocess.run(['python3', '-c', 
                'import psutil; print(psutil.cpu_percent(interval=1))'], 
                capture_output=True, text=True, timeout=5)
            return float(result.stdout.strip()) if result.returncode == 0 else 0.0
        except:
            return 0.0
    
    def get_memory_usage(self):
        """الحصول على استخدام الذاكرة"""
        try:
            result = subprocess.run(['python3', '-c', 
                'import psutil; print(psutil.virtual_memory().percent)'], 
                capture_output=True, text=True, timeout=5)
            return float(result.stdout.strip()) if result.returncode == 0 else 0.0
        except:
            return 0.0
    
    def get_disk_usage(self):
        """الحصول على استخدام القرص"""
        try:
            result = subprocess.run(['df', '-h', '/'], 
                                  capture_output=True, text=True, timeout=5)
            if result.returncode == 0:
                lines = result.stdout.strip().split('\n')
                if len(lines) > 1:
                    usage = lines[1].split()[-2]  # النسبة مئوية
                    return float(usage.rstrip('%'))
            return 0.0
        except:
            return 0.0
    
    def get_ros_topics(self):
        """الحصول على قائمة مواضيع ROS 2"""
        try:
            result = subprocess.run(['ros2', 'topic', 'list'], 
                                  capture_output=True, text=True, timeout=10)
            if result.returncode == 0:
                return result.stdout.strip().split('\n')
            return []
        except:
            return []
    
    def get_uptime(self):
        """الحصول على وقت التشغيل"""
        try:
            result = subprocess.run(['uptime'], capture_output=True, text=True, timeout=5)
            if result.returncode == 0:
                return result.stdout.strip()
            return 'غير متوفر'
        except:
            return 'غير متوفر'


class ThreadingHTTPServer(ThreadingMixIn, HTTPServer):
    """خادم HTTP مع دعم الخيوط المتعددة"""
    pass


def main():
    """الدالة الرئيسية"""
    import argparse
    
    parser = argparse.ArgumentParser(description='Drone Simulator Web Dashboard')
    parser.add_argument('--port', type=int, default=8080, help='Port to serve on (default: 8080)')
    parser.add_argument('--host', type=str, default='localhost', help='Host to serve on (default: localhost)')
    parser.add_argument('--debug', action='store_true', help='Enable debug mode')
    
    args = parser.parse_args()
    
    print(f"🚀 بدء خادم الويب لمحاكي الدرون")
    print(f"📍 العنوان: http://{args.host}:{args.port}")
    print(f"📁 مجلد الويب: {os.path.dirname(os.path.abspath(__file__))}")
    print("اضغط Ctrl+C للإيقاف")
    print("-" * 50)
    
    # إعداد الخادم
    try:
        server = ThreadingHTTPServer((args.host, args.port), DroneSimHTTPRequestHandler)
        
        if args.debug:
            print("🔧 وضع التطوير مفعّل")
        
        server.serve_forever()
        
    except KeyboardInterrupt:
        print("\n🛑 تم إيقاف الخادم")
    except Exception as e:
        print(f"❌ خطأ في بدء الخادم: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()