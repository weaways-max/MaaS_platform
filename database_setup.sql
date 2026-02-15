-- =====================================================
-- MaaS PLATFORM - COMPLETE DATABASE RESET AND SETUP
-- =====================================================
-- هذا الكود يمسح كل البيانات والجداول القديمة
-- ويعيد إنشاء كل الجداول المطلوبة للمنصة من جديد
-- =====================================================

-- مسح كل الجداول القديمة بالترتيب الصحيح مع CASCADE
DROP TABLE IF EXISTS student_results CASCADE;
DROP TABLE IF EXISTS quizzes CASCADE;
DROP TABLE IF EXISTS exams CASCADE;
DROP TABLE IF EXISTS course_subjects CASCADE;
DROP TABLE IF EXISTS courses CASCADE;
DROP TABLE IF EXISTS subjects CASCADE;
DROP TABLE IF EXISTS teachers CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- انتظر ثانية عشان تكتمل عملية المسح
DO $$ BEGIN PERFORM pg_sleep(1); END $$;

-- =====================================================
-- إنشاء الجداول الجديدة للمنصة
-- =====================================================

-- 1. جدول المستخدمين
CREATE TABLE users (
    id UUID PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255),
    role VARCHAR(50) DEFAULT 'student' CHECK (role IN ('student', 'teacher', 'admin')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. جدول المعلمين
CREATE TABLE teachers (
    id UUID PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    specialization VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. جدول المواد الدراسية
CREATE TABLE subjects (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    subject_name VARCHAR(255) NOT NULL,
    access_code VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    teacher_id UUID REFERENCES teachers(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. جدول الاختبارات
CREATE TABLE exams (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    subject_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    exam_layout JSONB NOT NULL,
    duration INTEGER DEFAULT 60, -- بالدقائق
    is_active BOOLEAN DEFAULT true,
    access_code VARCHAR(50) UNIQUE NOT NULL, -- كود الدخول للاختبار
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. جدول الأسئلة
CREATE TABLE quizzes (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    exam_id UUID REFERENCES exams(id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    q_type VARCHAR(50) NOT NULL CHECK (q_type IN ('mcq', 'mcq3', 'truefalse', 'essay', 'passage')),
    options JSONB,
    correct_answer TEXT,
    question_id VARCHAR(100),
    points INTEGER DEFAULT 1 CHECK (points > 0),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 6. جدول نتائج الطلاب
CREATE TABLE student_results (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    exam_id UUID REFERENCES exams(id) ON DELETE CASCADE,
    student_name VARCHAR(255) NOT NULL,
    student_email VARCHAR(255),
    student_id UUID REFERENCES users(id) ON DELETE SET NULL,
    answers JSONB NOT NULL,
    score DECIMAL(5,2),
    total_questions INTEGER,
    correct_answers INTEGER,
    percentage DECIMAL(5,2),
    time_taken INTEGER, -- بالدقائق
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. جدول الكورسات (للتطوير المستقبلي)
CREATE TABLE courses (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    teacher_id UUID REFERENCES teachers(id) ON DELETE CASCADE,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 8. جدول ربط الكورسات بالمواد
CREATE TABLE course_subjects (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    course_id UUID REFERENCES courses(id) ON DELETE CASCADE,
    subject_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(course_id, subject_id)
);

-- =====================================================
-- إنشاء المؤشرات لتحسين الأداء
-- =====================================================

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);

CREATE INDEX idx_teachers_email ON teachers(email);
CREATE INDEX idx_teachers_name ON teachers(name);

CREATE INDEX idx_subjects_teacher_id ON subjects(teacher_id);
CREATE INDEX idx_subjects_access_code ON subjects(access_code);

CREATE INDEX idx_exams_subject_id ON exams(subject_id);
CREATE INDEX idx_exams_is_active ON exams(is_active);
CREATE INDEX idx_exams_created_at ON exams(created_at);

CREATE INDEX idx_quizzes_exam_id ON quizzes(exam_id);
CREATE INDEX idx_quizzes_type ON quizzes(q_type);
CREATE INDEX idx_quizzes_question_id ON quizzes(question_id);

CREATE INDEX idx_student_results_exam_id ON student_results(exam_id);
CREATE INDEX idx_student_results_student_id ON student_results(student_id);
CREATE INDEX idx_student_results_submitted_at ON student_results(submitted_at);
CREATE INDEX idx_student_results_score ON student_results(score);

CREATE INDEX idx_courses_teacher_id ON courses(teacher_id);
CREATE INDEX idx_course_subjects_course_id ON course_subjects(course_id);
CREATE INDEX idx_course_subjects_subject_id ON course_subjects(subject_id);

-- =====================================================
-- إنشاء دوال مساعدة (Functions)
-- =====================================================

-- دالة لتحديث الوقت تلقائياً
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- تطبيق الدالة على الجداول اللي تحتاج updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_teachers_updated_at BEFORE UPDATE ON teachers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_subjects_updated_at BEFORE UPDATE ON subjects
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_exams_updated_at BEFORE UPDATE ON exams
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_courses_updated_at BEFORE UPDATE ON courses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- إدخال بيانات تجريبية للمواد الدراسية فقط (بدون اختبارات)
-- =====================================================

-- إضافة بيانات تجريبية للمواد الدراسية فقط
INSERT INTO subjects (subject_name, access_code, description, created_at) VALUES
    ('الرياضيات', 'MATH2024', 'مادة الرياضيات الأساسية', NOW()),
    ('اللغة العربية', 'ARABIC2024', 'مادة اللغة العربية', NOW()),
    ('العلوم', 'SCIENCE2024', 'مادة العلوم العامة', NOW()),
    ('البرمجة', 'PROGRAMMING2024', 'مادة البرمجة الأساسية', NOW()),
    ('اللغة الإنجليزية', 'ENGLISH2024', 'مادة اللغة الإنجليزية', NOW()),
    ('التاريخ', 'HISTORY2024', 'مادة التاريخ', NOW()),
    ('الجغرافيا', 'GEOGRAPHY2024', 'مادة الجغرافيا', NOW()),
    ('الفيزياء', 'PHYSICS2024', 'مادة الفيزياء', NOW()),
    ('الكيمياء', 'CHEMISTRY2024', 'مادة الكيمياء', NOW()),
    ('الأحياء', 'BIOLOGY2024', 'مادة الأحياء', NOW())
ON CONFLICT (access_code) DO NOTHING;

-- =====================================================
-- إضافة جدول الكورسات
-- =====================================================

CREATE TABLE IF NOT EXISTS courses (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(20) NOT NULL DEFAULT 'free', -- 'free' or 'paid'
    price DECIMAL(10, 2) DEFAULT 0,
    duration INTEGER NOT NULL, -- بالأسابيع
    level VARCHAR(20) NOT NULL DEFAULT 'beginner', -- 'beginner', 'intermediate', 'advanced'
    teacher_id UUID REFERENCES teachers(id) ON DELETE CASCADE,
    students_count INTEGER DEFAULT 0,
    rating DECIMAL(3, 2) DEFAULT 0,
    content JSONB, -- محتوى الكورس (فيديوهات، كتب، روابط)
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- إضافة جدول تسجيل الطلاب في الكورسات
-- =====================================================

CREATE TABLE IF NOT EXISTS student_courses (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    student_id UUID REFERENCES users(id) ON DELETE CASCADE,
    course_id UUID REFERENCES courses(id) ON DELETE CASCADE,
    enrolled_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    progress INTEGER DEFAULT 0, -- نسبة التقدم 0-100
    completed_at TIMESTAMP WITH TIME ZONE,
    UNIQUE(student_id, course_id)
);

-- =====================================================
-- إضافة جدول تقييمات الكورسات
-- =====================================================

CREATE TABLE IF NOT EXISTS course_ratings (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    course_id UUID REFERENCES courses(id) ON DELETE CASCADE,
    student_id UUID REFERENCES users(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    review TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(course_id, student_id)
);

-- =====================================================
-- إضافة جدول محتوى الكورسات
-- =====================================================

CREATE TABLE IF NOT EXISTS course_content (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    course_id UUID REFERENCES courses(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    type VARCHAR(20) NOT NULL, -- 'video', 'pdf', 'link', 'book', 'audio'
    url TEXT,
    duration INTEGER, -- بالدقائق للفيديوهات
    order_index INTEGER DEFAULT 0,
    is_free BOOLEAN DEFAULT false, -- هل المحتوى مجاني للمعاينة
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- إضافة جدول تقدم الطلاب في المحتوى
-- =====================================================

CREATE TABLE IF NOT EXISTS student_progress (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    student_id UUID REFERENCES users(id) ON DELETE CASCADE,
    content_id UUID REFERENCES course_content(id) ON DELETE CASCADE,
    completed BOOLEAN DEFAULT false,
    completed_at TIMESTAMP WITH TIME ZONE,
    UNIQUE(student_id, content_id)
);

-- =====================================================
-- إنشاء مؤشرات للتحسين الأداء
-- =====================================================

-- إنشاء مؤشر فريد لتحسين أداء قاعدة البيانات
CREATE OR REPLACE FUNCTION improve_exam_performance()
RETURNS void AS $$
BEGIN
    -- تحديث إحصائيات
    ANALYZE exams;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_exams_performance 
    ON exams (created_at, subject_id, is_active);
    
    -- تحسين استعلامات الطلاب
    ANALYZE student_results;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_student_performance 
    ON student_results (exam_id, student_id, submitted_at);
    
    -- تحسين استعلامات الأسئلة
    ANALYZE quizzes;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_quizzes_performance 
    ON quizzes (exam_id, q_type, question_id);
    
    -- تحديث إحصائيات المعلمين
    ANALYZE teachers;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_teachers_performance 
    ON teachers (created_at, specialization);
    
    -- تحديث إحصائيات المواد
    ANALYZE subjects;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_subjects_performance 
    ON subjects (teacher_id, created_at);
    
    -- تحسين استعلامات الكورسات
    ANALYZE courses;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_courses_performance 
    ON courses (teacher_id, type, level, is_active);
    
    -- تحسين استعلامات تسجيل الطلاب في الكورسات
    ANALYZE student_courses;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_student_courses_performance 
    ON student_courses (student_id, course_id, enrolled_at);
    
    -- تحسين استعلامات تقييمات الكورسات
    ANALYZE course_ratings;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_course_ratings_performance 
    ON course_ratings (course_id, rating, created_at);
    
    -- تحسين استعلامات محتوى الكورسات
    ANALYZE course_content;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_course_content_performance 
    ON course_content (course_id, type, order_index);
    
    -- تحسين استعلامات تقدم الطلاب
    ANALYZE student_progress;
    CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_student_progress_performance 
    ON student_progress (student_id, content_id, completed);
    
    RAISE NOTICE 'تم تحسين أداء قاعدة البيانات بنجاح!';
END;
$$

-- =====================================================
-- إنشاء مستخدم admin افتراضي
-- =====================================================

INSERT INTO users (id, email, full_name, role) VALUES 
('00000000-0000-0000-0000-000000000001', 'admin@maas.com', 'Admin MaaS', 'admin')
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- التحقق من إنشاء الجداول بنجاح
-- =====================================================

DO $$
DECLARE
    table_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO table_count
    FROM information_schema.tables 
    WHERE table_schema = 'public' 
    AND table_type = 'BASE TABLE'
    AND table_name IN ('users', 'teachers', 'subjects', 'exams', 'quizzes', 'student_results', 'courses', 'course_subjects');
    
    IF table_count = 8 THEN
        RAISE NOTICE '✅ تم إنشاء جميع الجداول بنجاح! عدد الجداول: %', table_count;
    ELSE
        RAISE NOTICE '⚠️ تم إنشاء % جدول من 8 جداول مطلوبة', table_count;
    END IF;
END $$;

-- =====================================================
-- عرض ملخص الجداول
-- =====================================================

SELECT 
    table_name,
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns 
WHERE table_schema = 'public' 
    AND table_name IN ('users', 'teachers', 'subjects', 'exams', 'quizzes', 'student_results')
ORDER BY table_name, ordinal_position;

-- =====================================================
-- رسالة نجاح
-- =====================================================

DO $$
BEGIN
    RAISE NOTICE '🎉 تم إعداد قاعدة بيانات MaaS بنجاح!';
    RAISE NOTICE '📊 عدد الجداول: 8';
    RAISE NOTICE '🔑 عدد المؤشرات: 20+';
    RAISE NOTICE '⚡ تم تفعيل دوال التحديث التلقائي';
    RAISE NOTICE '🚀 المنصة جاهزة للاستخدام!';
END $$;
