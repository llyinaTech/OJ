-- 创建在线判题系统各模块数据库
-- 设置默认字符集为 utf8mb4（支持完整的 Unicode，包括emoji），排序规则为通用排序
-- 1. 用户数据库（存储用户信息、权限、个人设置等）
CREATE DATABASE IF NOT EXISTS oj_user_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;

-- 2. 题目数据库（存储题目描述、输入输出样例、难度、标签等）
CREATE DATABASE IF NOT EXISTS oj_question_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;

-- 3. 提交数据库（存储用户代码提交记录、提交时间、语言等）
CREATE DATABASE IF NOT EXISTS oj_submission_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;

-- 4. 评测数据库（存储代码评测结果、耗时、内存占用、错误信息等）
CREATE DATABASE IF NOT EXISTS oj_judge_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;

-- 5. 竞赛数据库（存储竞赛信息、赛程、参赛人员、排名等）
CREATE DATABASE IF NOT EXISTS oj_contest_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;

-- 6. 统计数据库（存储系统级统计数据、用户答题统计、竞赛统计等）
CREATE DATABASE IF NOT EXISTS oj_stat_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;

-- 7. 文件数据库（存储测试用例文件、用户上传文件、题目附件等）
CREATE DATABASE IF NOT EXISTS oj_file_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;

-- 8. 认证数据库（存储登录凭证、token、权限认证相关信息）
CREATE DATABASE IF NOT EXISTS oj_auth_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;