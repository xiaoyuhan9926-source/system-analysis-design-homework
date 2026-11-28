-- ============================================================
-- 启贝口腔连锁运营管理系统 · 数据库设计
-- 依据课程报告第 9 章 ER 图：类→表、属性→列、关联→外键、多对多→关联表
-- 主键统一采用代理键（bigint 自增），领域编号作为普通列并建唯一索引
-- 业务域分组：① 客户获取与预约 ② 套餐与治疗转化 ③ 专家轮诊
--             ④ 诊后随访 ⑤ 耗材与采购 ⑥ 绩效与经营考核 ⑦ 组织与主数据
-- ============================================================
CREATE DATABASE IF NOT EXISTS qibei_ops DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE qibei_ops;

SET FOREIGN_KEY_CHECKS = 0;

-- ---------- ⑦ 组织与主数据 ----------
CREATE TABLE org_shop (
  id bigint NOT NULL AUTO_INCREMENT,
  shop_code varchar(20) NOT NULL COMMENT '领域编号',
  name varchar(80) NOT NULL,
  address varchar(200),
  tel varchar(30),
  chairs int DEFAULT 0,
  status varchar(20) DEFAULT '营业中',
  PRIMARY KEY (id), UNIQUE KEY uk_shop_code (shop_code)
) ENGINE=InnoDB COMMENT='门店';

CREATE TABLE org_staff (
  id bigint NOT NULL AUTO_INCREMENT,
  staff_code varchar(20) NOT NULL,
  name varchar(50) NOT NULL,
  role varchar(40) NOT NULL COMMENT '市场专员/客服/前台/咨询师/护士/医生/库存管理员/总部运营/总经理',
  shop_id bigint,
  tel varchar(30),
  PRIMARY KEY (id), UNIQUE KEY uk_staff_code (staff_code), KEY idx_role (role)
) ENGINE=InnoDB COMMENT='业务人员';

CREATE TABLE org_dict (
  id bigint NOT NULL AUTO_INCREMENT,
  dict_type varchar(40) NOT NULL COMMENT '未接受原因/专科/服务范围/耗材等',
  dict_code varchar(40) NOT NULL,
  dict_name varchar(80) NOT NULL,
  enabled tinyint DEFAULT 1,
  PRIMARY KEY (id), UNIQUE KEY uk_dict (dict_type, dict_code)
) ENGINE=InnoDB COMMENT='可配置字典';

CREATE TABLE app_state (
  id int NOT NULL,
  state_json longtext NOT NULL,
  updated_at datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB COMMENT='演示模式：整包状态存储（对接前端 /api/state）';

-- ---------- ① 客户获取与预约 ----------
CREATE TABLE mkt_campaign (
  id bigint NOT NULL AUTO_INCREMENT,
  campaign_code varchar(30) NOT NULL,
  name varchar(100) NOT NULL,
  start_date date, end_date date,
  shop_id bigint,
  PRIMARY KEY (id), UNIQUE KEY uk_campaign_code (campaign_code)
) ENGINE=InnoDB COMMENT='来源活动';

CREATE TABLE crm_lead (
  id bigint NOT NULL AUTO_INCREMENT,
  lead_no varchar(30) NOT NULL COMMENT '线索编号',
  patient_name varchar(50) NOT NULL,
  phone varchar(30) NOT NULL,
  source varchar(30),
  campaign_id bigint,
  intent_project varchar(80),
  shop_id bigint,
  owner_id bigint,
  status varchar(20) DEFAULT '待跟进',
  created_at datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), UNIQUE KEY uk_lead_no (lead_no),
  KEY idx_phone (phone), KEY idx_status (status)
) ENGINE=InnoDB COMMENT='客户线索（BR-01 短期重复提示）';

CREATE TABLE crm_contact_log (
  id bigint NOT NULL AUTO_INCREMENT,
  lead_id bigint NOT NULL,
  contact_time datetime NOT NULL,
  staff_id bigint,
  summary varchar(500),
  result varchar(30),
  next_date date,
  PRIMARY KEY (id), KEY idx_lead (lead_id)
) ENGINE=InnoDB COMMENT='联系记录（BR-03 只能追加）';

CREATE TABLE appt_appointment (
  id bigint NOT NULL AUTO_INCREMENT,
  appt_no varchar(30) NOT NULL,
  patient_id bigint NOT NULL,
  shop_id bigint NOT NULL,
  project varchar(80),
  appt_time datetime NOT NULL,
  doctor_id bigint,
  source varchar(30) COMMENT '电话/平台/现场',
  status varchar(20) DEFAULT '待到店',
  sync_status varchar(20) DEFAULT '已同步',
  PRIMARY KEY (id), UNIQUE KEY uk_appt_no (appt_no),
  KEY idx_patient_time (patient_id, appt_time),
  UNIQUE KEY uk_patient_slot (patient_id, appt_time) COMMENT 'BR-05 同一患者同一时段不得两个有效预约'
) ENGINE=InnoDB COMMENT='预约（BR-06 同步失败标记待同步）';

CREATE TABLE appt_platform_order (
  id bigint NOT NULL AUTO_INCREMENT,
  platform varchar(30) NOT NULL,
  platform_order_no varchar(80) NOT NULL,
  patient_id bigint,
  shop_id bigint,
  project varchar(80),
  appt_time datetime,
  accept_status varchar(20) DEFAULT '待确认',
  PRIMARY KEY (id),
  UNIQUE KEY uk_idempotent (platform, platform_order_no) COMMENT 'BR-07 幂等键'
) ENGINE=InnoDB COMMENT='平台预约';

CREATE TABLE appt_arrival (
  id bigint NOT NULL AUTO_INCREMENT,
  arrival_no varchar(30) NOT NULL,
  patient_id bigint NOT NULL,
  appt_id bigint,
  shop_id bigint NOT NULL,
  arrival_time datetime NOT NULL,
  is_scheduled tinyint DEFAULT 1,
  PRIMARY KEY (id), UNIQUE KEY uk_arrival_no (arrival_no),
  UNIQUE KEY uk_appt_arrival (appt_id) COMMENT 'BR-09 一个预约仅一条有效到店记录'
) ENGINE=InnoDB COMMENT='到店记录';

CREATE TABLE appt_sync_log (
  id bigint NOT NULL AUTO_INCREMENT,
  external_no varchar(80),
  biz_type varchar(40),
  sync_time datetime,
  sync_status varchar(20),
  fail_reason varchar(300),
  PRIMARY KEY (id), KEY idx_external (external_no)
) ENGINE=InnoDB COMMENT='外部系统同步日志';

-- ---------- ② 套餐与治疗转化 ----------
CREATE TABLE treat_coupon_order (
  id bigint NOT NULL AUTO_INCREMENT,
  platform varchar(30) NOT NULL,
  order_no varchar(80) NOT NULL,
  coupon_code varchar(80) NOT NULL,
  package_name varchar(100),
  platform_status varchar(20),
  PRIMARY KEY (id),
  UNIQUE KEY uk_coupon_idempotent (platform, order_no, coupon_code)
) ENGINE=InnoDB COMMENT='平台套餐订单';

CREATE TABLE treat_redemption (
  id bigint NOT NULL AUTO_INCREMENT,
  redemption_no varchar(30) NOT NULL,
  order_id bigint NOT NULL,
  platform varchar(30) NOT NULL,
  order_no varchar(80) NOT NULL,
  coupon_code varchar(80) NOT NULL,
  patient_id bigint NOT NULL,
  shop_id bigint NOT NULL,
  redeem_time datetime NOT NULL,
  result varchar(20),
  abnormal_reason varchar(300),
  sync_status varchar(20) DEFAULT '已同步',
  PRIMARY KEY (id), UNIQUE KEY uk_redemption_no (redemption_no),
  UNIQUE KEY uk_idempotent (platform, order_no, coupon_code) COMMENT 'BR-11 幂等键'
) ENGINE=InnoDB COMMENT='核销记录（BR-12 本系统不改平台券状态）';

CREATE TABLE treat_conversion (
  id bigint NOT NULL AUTO_INCREMENT,
  conversion_no varchar(30) NOT NULL,
  patient_id bigint NOT NULL,
  plan_desc varchar(300),
  communicate_time datetime,
  result varchar(20) COMMENT '接受/未接受',
  amount_range varchar(60),
  owner_id bigint,
  reject_reason varchar(200),
  next_date date,
  PRIMARY KEY (id), UNIQUE KEY uk_conversion_no (conversion_no), KEY idx_patient (patient_id)
) ENGINE=InnoDB COMMENT='方案转化（BR-14 只能追加）';

-- ---------- ③ 专家轮诊 ----------
CREATE TABLE wheel_demand (
  id bigint NOT NULL AUTO_INCREMENT,
  demand_no varchar(30) NOT NULL,
  shop_id bigint NOT NULL,
  specialty varchar(40),
  patient_count int,
  hope_date date,
  description varchar(500),
  status varchar(20) DEFAULT '待处理',
  PRIMARY KEY (id), UNIQUE KEY uk_demand_no (demand_no),
  KEY idx_dup (shop_id, specialty, hope_date) COMMENT 'BR-21 重复需求识别'
) ENGINE=InnoDB COMMENT='轮诊需求';

CREATE TABLE wheel_offer (
  id bigint NOT NULL AUTO_INCREMENT,
  doctor_id bigint NOT NULL,
  offer_date date NOT NULL,
  time_slot varchar(20),
  service_scope varchar(60),
  occupied tinyint DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uk_doctor_slot (doctor_id, offer_date, time_slot) COMMENT 'BR-23 同一专家同一时段唯一'
) ENGINE=InnoDB COMMENT='专家可出诊时段';

CREATE TABLE wheel_arrangement (
  id bigint NOT NULL AUTO_INCREMENT,
  arrange_no varchar(30) NOT NULL,
  demand_id bigint NOT NULL,
  offer_id bigint NOT NULL,
  shop_id bigint NOT NULL,
  doctor_id bigint NOT NULL,
  arrange_date date,
  status varchar(20) DEFAULT '已安排',
  PRIMARY KEY (id), UNIQUE KEY uk_arrange_no (arrange_no),
  UNIQUE KEY uk_offer_used (offer_id) COMMENT 'BR-25 一个时段只能被一条安排占用'
) ENGINE=InnoDB COMMENT='轮诊安排';

CREATE TABLE wheel_result (
  id bigint NOT NULL AUTO_INCREMENT,
  arrange_id bigint NOT NULL,
  actual_date date,
  patient_count int,
  projects varchar(300),
  abnormal varchar(300),
  finished varchar(20),
  satisfied tinyint,
  PRIMARY KEY (id), KEY idx_arrange (arrange_id)
) ENGINE=InnoDB COMMENT='轮诊结果（BR-27 安排日期后 7 日内登记）';

-- ---------- ④ 诊后随访 ----------
CREATE TABLE follow_plan (
  id bigint NOT NULL AUTO_INCREMENT,
  plan_no varchar(30) NOT NULL,
  patient_id bigint NOT NULL,
  project varchar(80),
  plan_date date NOT NULL,
  nurse_id bigint,
  point varchar(300),
  risk_level varchar(20) DEFAULT '常规',
  status varchar(20) DEFAULT '待执行',
  PRIMARY KEY (id), UNIQUE KEY uk_plan_no (plan_no),
  UNIQUE KEY uk_patient_project (patient_id, project) COMMENT 'BR-16 同一患者同一项目不得两条有效计划'
) ENGINE=InnoDB COMMENT='随访计划';

CREATE TABLE follow_record (
  id bigint NOT NULL AUTO_INCREMENT,
  plan_id bigint NOT NULL,
  contact_time datetime,
  recovery varchar(500),
  education varchar(500),
  result_type varchar(20),
  notified_doctor tinyint DEFAULT 0,
  PRIMARY KEY (id), KEY idx_plan (plan_id)
) ENGINE=InnoDB COMMENT='随访记录（BR-17 只能追加，BR-18 异常当日通知）';

CREATE TABLE follow_revisit (
  id bigint NOT NULL AUTO_INCREMENT,
  revisit_no varchar(30) NOT NULL,
  patient_id bigint NOT NULL,
  origin_record_no varchar(60) COMMENT '关联原诊疗记录',
  shop_id bigint,
  doctor_id bigint,
  revisit_time datetime,
  confirm_result varchar(20),
  reason varchar(200),
  PRIMARY KEY (id), UNIQUE KEY uk_revisit_no (revisit_no)
) ENGINE=InnoDB COMMENT='复诊安排（BR-19 关联原诊疗，BR-20 未确认不计入）';

-- ---------- ⑤ 耗材与采购 ----------
CREATE TABLE stock_item (
  id bigint NOT NULL AUTO_INCREMENT,
  shop_id bigint NOT NULL,
  material_code varchar(40) NOT NULL,
  material_name varchar(100) NOT NULL,
  unit varchar(20),
  available_qty int DEFAULT 0,
  in_transit_qty int DEFAULT 0,
  safety_qty int DEFAULT 0,
  batch varchar(60),
  expire_date date,
  PRIMARY KEY (id), UNIQUE KEY uk_shop_material (shop_id, material_code)
) ENGINE=InnoDB COMMENT='门店库存项目';

CREATE TABLE stock_transaction (
  id bigint NOT NULL AUTO_INCREMENT,
  tx_no varchar(30) NOT NULL,
  stock_item_id bigint NOT NULL,
  tx_type varchar(10) COMMENT '入库/出库',
  qty int NOT NULL,
  batch varchar(60),
  expire_date date,
  occurred_at datetime,
  operator_id bigint,
  PRIMARY KEY (id), UNIQUE KEY uk_tx_no (tx_no), KEY idx_item (stock_item_id)
) ENGINE=InnoDB COMMENT='出入库记录（BR-29 不得为负，BR-30 批次效期必填）';

CREATE TABLE stock_replenish (
  id bigint NOT NULL AUTO_INCREMENT,
  apply_no varchar(30) NOT NULL,
  shop_id bigint NOT NULL,
  material_code varchar(40) NOT NULL,
  apply_qty int NOT NULL,
  hope_date date,
  applicant_id bigint,
  status varchar(20) DEFAULT '待审核',
  reject_reason varchar(200),
  PRIMARY KEY (id), UNIQUE KEY uk_apply_no (apply_no)
) ENGINE=InnoDB COMMENT='补充申请（BR-31 在途抵扣）';

CREATE TABLE stock_approval (
  id bigint NOT NULL AUTO_INCREMENT,
  apply_id bigint NOT NULL,
  approver_id bigint NOT NULL,
  approved_at datetime,
  result varchar(20),
  adjusted_qty int,
  reject_reason varchar(200),
  PRIMARY KEY (id), KEY idx_apply (apply_id)
) ENGINE=InnoDB COMMENT='审核结果（BR-33 不得审核本人申请，BR-34 不可删除）';

CREATE TABLE purchase_order (
  id bigint NOT NULL AUTO_INCREMENT,
  po_no varchar(30) NOT NULL,
  supplier varchar(100),
  po_date date,
  amount decimal(12,2),
  status varchar(20),
  PRIMARY KEY (id), UNIQUE KEY uk_po_no (po_no)
) ENGINE=InnoDB COMMENT='采购单';

CREATE TABLE purchase_item (
  id bigint NOT NULL AUTO_INCREMENT,
  po_id bigint NOT NULL,
  material_code varchar(40) NOT NULL,
  qty int NOT NULL,
  unit_price decimal(10,2),
  deliver_shop_id bigint,
  PRIMARY KEY (id), KEY idx_po (po_id)
) ENGINE=InnoDB COMMENT='采购明细（BR-36 关联被覆盖的补充申请）';

CREATE TABLE stock_acceptance (
  id bigint NOT NULL AUTO_INCREMENT,
  accept_no varchar(30) NOT NULL,
  po_id bigint NOT NULL,
  shop_id bigint NOT NULL,
  received_qty int,
  batch varchar(60),
  expire_date date,
  quality_result varchar(20),
  difference varchar(300),
  PRIMARY KEY (id), UNIQUE KEY uk_accept_no (accept_no)
) ENGINE=InnoDB COMMENT='验收记录（BR-37/38 不合格不计入可用库存）';

-- ---------- ⑥ 绩效与经营考核 ----------
CREATE TABLE perf_period (
  id bigint NOT NULL AUTO_INCREMENT,
  period_month varchar(7) NOT NULL,
  rule_version varchar(20) NOT NULL,
  completeness varchar(20),
  status varchar(30) DEFAULT '待门店核对',
  PRIMARY KEY (id), UNIQUE KEY uk_period_version (period_month, rule_version)
) ENGINE=InnoDB COMMENT='考核周期（BR-39 规则版本化）';

CREATE TABLE perf_doctor_result (
  id bigint NOT NULL AUTO_INCREMENT,
  period_id bigint NOT NULL,
  doctor_id bigint NOT NULL,
  score decimal(10,2),
  amount decimal(12,2),
  basis varchar(500),
  rule_version varchar(20),
  status varchar(20),
  PRIMARY KEY (id), UNIQUE KEY uk_period_doctor (period_id, doctor_id)
) ENGINE=InnoDB COMMENT='医生绩效结果';

CREATE TABLE perf_shop_assessment (
  id bigint NOT NULL AUTO_INCREMENT,
  period_id bigint NOT NULL,
  shop_id bigint NOT NULL,
  arrival_rate decimal(5,2),
  convert_rate decimal(5,2),
  follow_rate decimal(5,2),
  score decimal(10,2),
  rule_version varchar(20),
  status varchar(20),
  PRIMARY KEY (id), UNIQUE KEY uk_period_shop (period_id, shop_id)
) ENGINE=InnoDB COMMENT='门店经营考核';

CREATE TABLE perf_objection (
  id bigint NOT NULL AUTO_INCREMENT,
  objection_no varchar(30) NOT NULL,
  period_id bigint NOT NULL,
  shop_id bigint NOT NULL,
  item varchar(80),
  reason varchar(500),
  evidence varchar(500),
  handling varchar(500),
  status varchar(20),
  PRIMARY KEY (id), UNIQUE KEY uk_objection_no (objection_no)
) ENGINE=InnoDB COMMENT='数据异议（BR-42 必须附证据）';

CREATE TABLE perf_adjustment (
  id bigint NOT NULL AUTO_INCREMENT,
  period_id bigint NOT NULL,
  shop_id bigint NOT NULL,
  item varchar(80),
  before_value varchar(80),
  after_value varchar(80),
  reason varchar(500),
  basis varchar(500),
  operator_id bigint,
  PRIMARY KEY (id)
) ENGINE=InnoDB COMMENT='调整记录（BR-43 保留前后值与理由）';

CREATE TABLE perf_confirmation (
  id bigint NOT NULL AUTO_INCREMENT,
  period_id bigint NOT NULL,
  confirmer_id bigint,
  confirmed_at datetime,
  opinion varchar(500),
  locked tinyint DEFAULT 1,
  PRIMARY KEY (id), KEY idx_period (period_id)
) ENGINE=InnoDB COMMENT='确认记录（BR-45/46 锁定）';

CREATE TABLE sys_operation_log (
  id bigint NOT NULL AUTO_INCREMENT,
  operator_id bigint,
  action varchar(80),
  detail varchar(500),
  patient_id bigint,
  shop_id bigint,
  occurred_at datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id), KEY idx_time (occurred_at)
) ENGINE=InnoDB COMMENT='操作日志';

SET FOREIGN_KEY_CHECKS = 1;

-- ---------- 初始化主数据 ----------
INSERT INTO org_shop (shop_code, name, chairs) VALUES
('S1','总部旗舰店',10),('S2','河西店',6),('S3','城北店',5);
INSERT INTO org_staff (staff_code, name, role, shop_id) VALUES
('U01','郝寒冬','院长/医生',1),('U02','林晓','前台人员',1),('U03','刘倩','口腔咨询师',1),
('U04','王慧','护士',1),('U05','张三','库存管理员',2),('U06','总部运营','总部运营负责人',1),
('U07','总经理','总经理',1);
INSERT INTO app_state (id, state_json) VALUES (1, '{}');

SELECT '数据库初始化完成：共 30 张表' AS result;
