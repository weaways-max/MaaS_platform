-- =====================================================
-- إصلاح قاعدة البيانات - نظام الكورسات المتطور
-- =====================================================

-- حذف الجداول القديمة إذا وجدت (للتجديد الكامل)
DROP TABLE IF EXISTS student_progress CASCADE;
DROP TABLE IF EXISTS course_content CASCADE;
DROP TABLE IF EXISTS course_ratings CASCADE;
DROP TABLE IF EXISTS student_courses CASCADE;
DROP TABLE IF EXISTS courses CASCADE;

-- =====================================================
-- إنشاء جدول الكورسات
-- =====================================================
CREATE TABLE courses (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(20) NOT NULL DEFAULT 'free' CHECK (type IN ('free', 'paid')),
    price DECIMAL(10, 2) DEFAULT 0,
    duration INTEGER NOT NULL CHECK (duration > 0),
    level VARCHAR(20) NOT NULL DEFAULT 'beginner' CHECK (level IN ('beginner', 'intermediate', 'advanced')),
    teacher_id UUID REFERENCES teachers(id) ON DELETE SET NULL,
    students_count INTEGER DEFAULT 0 CHECK (students_count >= 0),
    rating DECIMAL(3, 2) DEFAULT 0 CHECK (rating >= 0 AND rating <= 5),
    content JSONB DEFAULT '[]',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- إنشاء جدول تسجيل الطلاب في الكورسات
-- =====================================================
CREATE TABLE student_courses (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    student_id UUID REFERENCES users(id) ON DELETE CASCADE,
    course_id UUID REFERENCES courses(id) ON DELETE CASCADE,
    enrolled_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    progress INTEGER DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    completed_at TIMESTAMP WITH TIME ZONE,
    UNIQUE(student_id, course_id)
);

-- =====================================================
-- إنشاء جدول تقييمات الكورسات
-- =====================================================
CREATE TABLE course_ratings (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    course_id UUID REFERENCES courses(id) ON DELETE CASCADE,
    student_id UUID REFERENCES users(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    review TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(course_id, student_id)
);

-- =====================================================
-- إنشاء جدول محتوى الكورسات
-- =====================================================
CREATE TABLE course_content (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    course_id UUID REFERENCES courses(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('video', 'pdf', 'link', 'book', 'audio')),
    url TEXT,
    duration INTEGER CHECK (duration > 0),
    order_index INTEGER DEFAULT 0 CHECK (order_index >= 0),
    is_free BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- إنشاء جدول تقدم الطلاب في المحتوى
-- =====================================================
CREATE TABLE student_progress (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    student_id UUID REFERENCES users(id) ON DELETE CASCADE,
    content_id UUID REFERENCES course_content(id) ON DELETE CASCADE,
    completed BOOLEAN DEFAULT false,
    completed_at TIMESTAMP WITH TIME ZONE,
    UNIQUE(student_id, content_id)
);

-- =====================================================
-- إنشاء فهارس لتحسين الأداء
-- =====================================================

-- فهارس الكورسات
CREATE INDEX idx_courses_teacher_id ON courses(teacher_id);
CREATE INDEX idx_courses_type ON courses(type);
CREATE INDEX idx_courses_level ON courses(level);
CREATE INDEX idx_courses_is_active ON courses(is_active);
CREATE INDEX idx_courses_created_at ON courses(created_at);

-- فهارس تسجيل الطلاب
CREATE INDEX idx_student_courses_student_id ON student_courses(student_id);
CREATE INDEX idx_student_courses_course_id ON student_courses(course_id);
CREATE INDEX idx_student_courses_enrolled_at ON student_courses(enrolled_at);

-- فهارس التقييمات
CREATE INDEX idx_course_ratings_course_id ON course_ratings(course_id);
CREATE INDEX idx_course_ratings_student_id ON course_ratings(student_id);
CREATE INDEX idx_course_ratings_rating ON course_ratings(rating);

-- فهارس المحتوى
CREATE INDEX idx_course_content_course_id ON course_content(course_id);
CREATE INDEX idx_course_content_type ON course_content(type);
CREATE INDEX idx_course_content_order_index ON course_content(order_index);

-- فهارس التقدم
CREATE INDEX idx_student_progress_student_id ON student_progress(student_id);
CREATE INDEX idx_student_progress_content_id ON student_progress(content_id);
CREATE INDEX idx_student_progress_completed ON student_progress(completed);

-- =====================================================
-- إنشاء دوال مساعدة
-- =====================================================

-- دالة لتحديث عدد الطلاب في الكورس
CREATE OR REPLACE FUNCTION update_course_students_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE courses SET students_count = students_count + 1 WHERE id = NEW.course_id;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE courses SET students_count = students_count - 1 WHERE id = OLD.course_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- إنشاء التريجر لتحديث عدد الطلاب
CREATE TRIGGER trigger_update_course_students_count
    AFTER INSERT OR DELETE ON student_courses
    FOR EACH ROW EXECUTE FUNCTION update_course_students_count();

-- دالة لتحديث متوسط تقييم الكورس
CREATE OR REPLACE FUNCTION update_course_rating()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE courses 
    SET rating = (
        SELECT COALESCE(AVG(rating), 0) 
        FROM course_ratings 
        WHERE course_id = COALESCE(NEW.course_id, OLD.course_id)
    )
    WHERE id = COALESCE(NEW.course_id, OLD.course_id);
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- إنشاء التريجر لتحديث التقييم
CREATE TRIGGER trigger_update_course_rating
    AFTER INSERT OR UPDATE OR DELETE ON course_ratings
    FOR EACH ROW EXECUTE FUNCTION update_course_rating();

-- =====================================================
-- إضافة بيانات تجريبية للكورسات (محذوفة للبدء الفعلي)
-- =====================================================

-- تم حذف البيانات التجريبية للبدء الفعلي
-- يمكنك إضافة كورساتك الخاصة من خلال لوحة التحكم

-- =====================================================
-- إنشاء مجلد التخزين للكورسات
-- =====================================================

-- إنشاء bucket للتخزين (إذا لم يكن موجوداً)
INSERT INTO storage.buckets (id, name, public) VALUES 
('course-content', 'course-content', true)
ON CONFLICT (id) DO NOTHING;

-- إعطاء صلاحيات الوصول للتخزين
CREATE POLICY "Users can upload course content" ON storage.objects
FOR ALL USING (bucket_id = 'course-content')
WITH CHECK (bucket_id = 'course-content');

-- =====================================================
-- مسح جميع البيانات التجريبية للبدء الفعلي
-- =====================================================

-- مسح جميع الكورسات التجريبية
DELETE FROM courses WHERE title LIKE '%كورس%';

-- مسح جميع تسجيلات الطلاب التجريبية
DELETE FROM student_courses;

-- مسح جميع التقييمات التجريبية
DELETE FROM course_ratings;

-- مسح جميع محتوى الكورسات التجريبي
DELETE FROM course_content;

-- مسح جميع تقدم الطلاب التجريبي
DELETE FROM student_progress;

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
    AND table_name IN ('courses', 'student_courses', 'course_ratings', 'course_content', 'student_progress');
    
    IF table_count = 5 THEN
        RAISE NOTICE '✅ تم إنشاء جميع جداول الكورسات بنجاح!';
        RAISE NOTICE '📊 عدد الجداول المنشأة: %', table_count;
    ELSE
        RAISE NOTICE '❌ هناك مشكلة في إنشاء الجداول';
        RAISE NOTICE '📊 عدد الجداول المنشأة: %', table_count;
    END IF;
END $$;

-- =====================================================
-- عرض معلومات الجداول
-- =====================================================

-- عرض جميع الجداول المتعلقة بالكورسات
SELECT 
    table_name,
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name IN ('courses', 'student_courses', 'course_ratings', 'course_content', 'student_progress')
ORDER BY table_name, ordinal_position;

-- =====================================================
-- نهاية الإصلاح
-- =====================================================
