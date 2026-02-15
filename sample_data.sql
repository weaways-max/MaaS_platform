-- =====================================================
-- بيانات تجريبية كاملة للنظام (للاختبار فقط)
-- =====================================================

-- مسح البيانات القديمة أولاً
DELETE FROM student_progress WHERE 1=1;
DELETE FROM course_content WHERE 1=1;
DELETE FROM course_ratings WHERE 1=1;
DELETE FROM student_courses WHERE 1=1;
DELETE FROM courses WHERE 1=1;

-- =====================================================
-- إضافة معلمين تجريبيين (إذا لم يوجدوا)
-- =====================================================

INSERT INTO teachers (id, user_id, name, email, specialization, bio, experience_years, rating, is_active, created_at) VALUES
('11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222', 'أحمد محمد', 'ahmed@teacher.com', 'الرياضيات', 'معلم رياضيات محترف بخبرة 15 عاماً', 15, 4.8, true, NOW()),
('33333333-3333-3333-3333-333333333333', '44444444-4444-4444-4444-444444444444', 'فاطمة علي', 'fatima@teacher.com', 'اللغة العربية', 'معلمة لغة عربية متخصصة في النحو والصرف', 10, 4.9, true, NOW()),
('55555555-5555-5555-5555-555555555555', '66666666-6666-6666-6666-666666666666', 'خالد سالم', 'khaled@teacher.com', 'البرمجة', 'مطور برمجيات ومهندس برمجيات', 12, 4.7, true, NOW())
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- إضافة طلاب تجريبيين (للاختبار)
-- =====================================================

INSERT INTO users (id, email, full_name, role, created_at) VALUES
('77777777-7777-7777-7777-777777777777', 'student1@email.com', 'محمد أحمد', 'student', NOW()),
('88888888-8888-8888-8888-888888888888', 'student2@email.com', 'فاطمة محمد', 'student', NOW()),
('99999999-9999-9999-9999-999999999999', 'student3@email.com', 'علي خالد', 'student', NOW())
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- إضافة كورسات تجريبية متنوعة
-- =====================================================

INSERT INTO courses (id, title, description, type, price, duration, level, teacher_id, students_count, rating, content, is_active, created_at) VALUES

-- كورس الرياضيات المتقدمة
('aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 
'كورس الرياضيات المتقدمة', 
'تعلم الرياضيات المتقدمة من الصفر إلى الاحتراف. يشمل الجبر والتفاضل والتكامل والإحصاء مع أمثلة عملية وتطبيقات.', 
'paid', 299.99, 8, 'advanced', 
'11111111-1111-1111-1111-111111111111', 45, 4.8, 
'[
  {"type": "video", "title": "مقدمة في الرياضيات المتقدمة", "url": "https://example.com/math-intro.mp4", "duration": 45},
  {"type": "pdf", "title": "كتاب الرياضيات المتقدمة", "url": "https://example.com/math-book.pdf"},
  {"type": "video", "title": "الجبر الخطي", "url": "https://example.com/linear-algebra.mp4", "duration": 60},
  {"type": "link", "title": "روابط مفيدة للرياضيات", "url": "https://example.com/math-resources"},
  {"type": "pdf", "title": "تمارين محلولة", "url": "https://example.com/math-exercises.pdf"}
]', 
true, NOW()),

-- كورس البرمجة للمبتدئين
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb', 
'كورس البرمجة للمبتدئين', 
'تعلم البرمجة من الصفر باستخدام لغة Python. يغطي الأساسيات والمتوسطات مع مشاريع عملية. مثالي للمبتدئين الذين يريدون دخول عالم البرمجة.', 
'free', 0, 6, 'beginner', 
'55555555-5555-5555-5555-555555555555', 120, 4.9, 
'[
  {"type": "video", "title": "مقدمة في البرمجة", "url": "https://example.com/python-intro.mp4", "duration": 30},
  {"type": "video", "title": "المتغيرات والأنواع", "url": "https://example.com/python-variables.mp4", "duration": 45},
  {"type": "pdf", "title": "كتاب البرمجة للمبتدئين", "url": "https://example.com/python-book.pdf"},
  {"type": "link", "title": "مترجم Python أونلاين", "url": "https://example.com/python-compiler"}
]', 
true, NOW()),

-- كورس اللغة العربية
('cccccccc-cccc-cccc-cccc-cccccccccccc', 
'كورس اللغة العربية', 
'تحسين مهاراتك في اللغة العربية من النحو والصرف والبلاغة والأدب. يركز على تطبيق القواعد في الكتابة والتحدث.', 
'paid', 199.99, 12, 'intermediate', 
'33333333-3333-3333-3333-333333333333', 85, 4.7, 
'[
  {"type": "video", "title": "أساسيات النحو", "url": "https://example.com/arabic-grammar.mp4", "duration": 50},
  {"type": "pdf", "title": "قواعد اللغة العربية", "url": "https://example.com/arabic-rules.pdf"},
  {"type": "audio", "title": "تمارين صوتية", "url": "https://example.com/arabic-exercises.mp3"},
  {"type": "video", "title": "البلاغة والبيان", "url": "https://example.com/arabic-rhetoric.mp4", "duration": 40}
]', 
true, NOW()),

-- كورس الفيزياء التطبيقية
('dddddddd-dddd-dddd-dddd-dddddddddddd', 
'كورس الفيزياء التطبيقية', 
'تعلم مبادئ الفيزياء التطبيقية وتطبيقاتها في الحياة اليومية. يشمل الميكانيكا والكهرباء والموجات والضوء.', 
'paid', 249.99, 10, 'intermediate', 
'33333333-3333-3333-3333-333333333333', 62, 4.6, 
'[
  {"type": "video", "title": "مقدمة في الفيزياء", "url": "https://example.com/physics-intro.mp4", "duration": 35},
  {"type": "pdf", "title": "كتاب الفيزياء التطبيقية", "url": "https://example.com/physics-book.pdf"},
  {"type": "link", "title": "محاكيات الفيزياء أونلاين", "url": "https://example.com/physics-sims"}
]', 
true, NOW()),

-- كورس تطوير الويب
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 
'كورس تطوير الويب الحديث', 
'تعلم تطوير المواقع الحديثة باستخدام HTML, CSS, JavaScript, React. من الصفر إلى مستوى محترف مع مشاريع عملية.', 
'paid', 399.99, 16, 'advanced', 
'55555555-5555-5555-5555-555555555555', 95, 4.8, 
'[
  {"type": "video", "title": "HTML و CSS الأساسيات", "url": "https://example.com/html-css.mp4", "duration": 60},
  {"type": "video", "title": "JavaScript المتقدم", "url": "https://example.com/javascript-advanced.mp4", "duration": 90},
  {"type": "pdf", "title": "دليل تطوير الويب", "url": "https://example.com/web-dev-guide.pdf"},
  {"type": "link", "title": "أدوات تطوير الويب", "url": "https://example.com/web-tools"}
]', 
true, NOW())

ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- إضافة محتوى الكورسات في جدول منفصل
-- =====================================================

INSERT INTO course_content (course_id, title, type, url, duration, order_index, is_free, created_at) VALUES

-- محتوى كورس الرياضيات
('aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'مقدمة في الرياضيات المتقدمة', 'video', 'https://example.com/math-intro.mp4', 45, 1, true, NOW()),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'كتاب الرياضيات المتقدمة', 'pdf', 'https://example.com/math-book.pdf', 0, 2, false, NOW()),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'الجبر الخطي', 'video', 'https://example.com/linear-algebra.mp4', 60, 3, false, NOW()),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'روابط مفيدة للرياضيات', 'link', 'https://example.com/math-resources', 0, 4, true, NOW()),

-- محتوى كورس البرمجة
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb', 'مقدمة في البرمجة', 'video', 'https://example.com/python-intro.mp4', 30, 1, true, NOW()),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb', 'المتغيرات والأنواع', 'video', 'https://example.com/python-variables.mp4', 45, 2, false, NOW()),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb', 'كتاب البرمجة للمبتدئين', 'pdf', 'https://example.com/python-book.pdf', 0, 3, false, NOW()),

-- محتوى كورس اللغة العربية
('cccccccc-cccc-cccc-cccc-cccccccccccc', 'أساسيات النحو', 'video', 'https://example.com/arabic-grammar.mp4', 50, 1, true, NOW()),
('cccccccc-cccc-cccc-cccc-cccccccccccc', 'قواعد اللغة العربية', 'pdf', 'https://example.com/arabic-rules.pdf', 0, 2, false, NOW()),

-- محتوى كورس الفيزياء
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'مقدمة في الفيزياء', 'video', 'https://example.com/physics-intro.mp4', 35, 1, true, NOW()),
('dddddddd-dddd-dddd-dddd-dddddddddddd', 'كتاب الفيزياء التطبيقية', 'pdf', 'https://example.com/physics-book.pdf', 0, 2, false, NOW())

ON CONFLICT DO NOTHING;

-- =====================================================
-- تسجيل الطلاب في الكورسات
-- =====================================================

INSERT INTO student_courses (student_id, course_id, enrolled_at, progress) VALUES
('77777777-7777-7777-7777-777777777777', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', NOW(), 75),
('77777777-7777-7777-7777-777777777777', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb', NOW(), 100),
('88888888-8888-8888-8888-888888888888', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', NOW(), 30),
('88888888-8888-8888-8888-888888888888', 'cccccccc-cccc-cccc-cccc-cccccccccccc', NOW(), 45),
('99999999-9999-9999-9999-999999999999', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb', NOW(), 60),
('99999999-9999-9999-9999-999999999999', 'dddddddd-dddd-dddd-dddd-dddddddddddd', NOW(), 20)

ON CONFLICT (student_id, course_id) DO NOTHING;

-- =====================================================
-- تقييمات الطلاب للكورسات
-- =====================================================

INSERT INTO course_ratings (course_id, student_id, rating, review, created_at) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '77777777-7777-7777-7777-777777777777', 5, 'كورس ممتاز جداً! المعلم يشرح بطريقة رائعة والمحتوى منظم جداً.', NOW()),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb', '77777777-7777-7777-7777-777777777777', 5, 'أفضل كورس برمجة للمبتدئين! مجاني ومفيد جداً.', NOW()),
('cccccccc-cccc-cccc-cccc-cccccccccccc', '88888888-8888-8888-8888-888888888888', 4, 'كورس جيد لكن يحتاج إلى تحديث في بعض الأجزاء.', NOW()),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '88888888-8888-8888-8888-888888888888', 4, 'محتوى ممتاز لكن صعب بعض الشيء للمبتدئين.', NOW())

ON CONFLICT (course_id, student_id) DO NOTHING;

-- =====================================================
-- تقدم الطلاب في المحتوى
-- =====================================================

INSERT INTO student_progress (student_id, content_id, completed, completed_at) VALUES
('77777777-7777-7777-7777-777777777777', (SELECT id FROM course_content WHERE course_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa' AND title = 'مقدمة في الرياضيات المتقدمة' LIMIT 1), true, NOW()),
('77777777-7777-7777-7777-777777777777', (SELECT id FROM course_content WHERE course_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa' AND title = 'كتاب الرياضيات المتقدمة' LIMIT 1), true, NOW()),
('77777777-7777-7777-7777-777777777777', (SELECT id FROM course_content WHERE course_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa' AND title = 'الجبر الخطي' LIMIT 1), false, NULL),
('77777777-7777-7777-7777-777777777777', (SELECT id FROM course_content WHERE course_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb' AND title = 'مقدمة في البرمجة' LIMIT 1), true, NOW()),
('77777777-7777-7777-7777-777777777777', (SELECT id FROM course_content WHERE course_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbbb' AND title = 'المتغيرات والأنواع' LIMIT 1), true, NOW()),
('88888888-8888-8888-8888-888888888888', (SELECT id FROM course_content WHERE course_id = 'cccccccc-cccc-cccc-cccc-cccccccccccc' AND title = 'أساسيات النحو' LIMIT 1), true, NOW())

ON CONFLICT (student_id, content_id) DO NOTHING;

-- =====================================================
-- عرض البيانات التجريبية
-- =====================================================

-- عرض المعلمين
SELECT 'المعلمون التجريبيون:' as info;
SELECT id, name, email, specialization, experience_years, rating FROM teachers ORDER BY created_at;

-- عرض الكورسات
SELECT 'الكورسات التجريبية:' as info;
SELECT id, title, type, price, duration, level, teacher_id, students_count, rating FROM courses ORDER BY created_at;

-- عرض تسجيلات الطلاب
SELECT 'تسجيلات الطلاب التجريبية:' as info;
SELECT sc.id, sc.student_id, sc.course_id, sc.enrolled_at, sc.progress, u.full_name as student_name, c.title as course_name 
FROM student_courses sc 
JOIN users u ON sc.student_id = u.id 
JOIN courses c ON sc.course_id = c.id 
ORDER BY sc.enrolled_at;

-- عرض التقييمات
SELECT 'تقييمات الكورسات التجريبية:' as info;
SELECT cr.id, cr.course_id, cr.student_id, cr.rating, cr.review, u.full_name as student_name, c.title as course_name 
FROM course_ratings cr 
JOIN users u ON cr.student_id = u.id 
JOIN courses c ON cr.course_id = c.id 
ORDER BY cr.created_at;

-- =====================================================
-- نهاية البيانات التجريبية
-- =====================================================
