-- =====================================================
-- إضافة حقل status لجدول student_results
-- =====================================================

-- إضافة حقل status إذا لم يكن موجوداً
ALTER TABLE student_results 
ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'pending';

-- إضافة قيد CHECK للتأكد من القيم المسموح بها
ALTER TABLE student_results 
ADD CONSTRAINT IF NOT EXISTS check_status 
CHECK (status IN ('pending', 'approved', 'rejected'));

-- إنشاء index لتحسين الأداء
CREATE INDEX IF NOT EXISTS idx_student_results_status 
ON student_results(status);

-- تحديث جميع السجلات الحالية لتكون 'pending'
UPDATE student_results 
SET status = 'pending' 
WHERE status IS NULL;

-- التحقق من الإضافة بنجاح
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'student_results' 
        AND column_name = 'status'
    ) THEN
        RAISE NOTICE '✅ تم إضافة حقل status بنجاح لجدول student_results';
    ELSE
        RAISE NOTICE '❌ لم يتم إضافة حقل status';
    END IF;
END $$;

-- عرض عدد السجلات لكل status
SELECT 
    status,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM student_results), 2) as percentage
FROM student_results 
GROUP BY status 
ORDER BY status;
