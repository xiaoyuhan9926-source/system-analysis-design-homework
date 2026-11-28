/* 启贝口腔连锁运营管理系统 · API 服务（阿里云 ECS 生产版）
 * 数据库：MySQL 8（强制），数据持久化到服务器磁盘
 * 写入策略：
 *   1) 整包 state 写入 app_state.state_json（前端 /api/state 直接读写）
 *   2) 同步展开到 30 张业务表（老师用 Navicat 可看到真实表数据，与报告 ER 图对应）
 * 接口：
 *   GET  /api/health       -> { ok, storage:'mysql', db, time }
 *   GET  /api/state        -> { ok, state }
 *   PUT  /api/state        <- { state }  保存并同步到业务表
 *   GET  /api/db/tables    -> 各业务表行数统计
 *   POST /api/mock/lsy     -> 轻松牙医 Mock 适配器
 */
'use strict';
const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');

const app = express();
const PORT = process.env.PORT || 3000;
const DB = {
  host: process.env.DB_HOST || 'mysql',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || 'qibei',
  password: process.env.DB_PASS || 'qibei123456',
  database: process.env.DB_NAME || 'qibei_ops',
  waitForConnections: true,
  connectionLimit: 10,
  charset: 'utf8mb4'
};
const pool = mysql.createPool(DB);

app.use(cors({ origin: true, credentials: true }));
app.use(express.json({ limit: '5mb' }));

/* ---------- state 数组 -> 业务表 映射（与 schema.sql 对应） ---------- */
const TABLE_MAP = [
  ['leads', 'crm_lead', ['lead_no', 'patient_name', 'phone', 'source', 'intent_project', 'status']],
  ['contacts', 'crm_contact_log', ['contact_time', 'summary', 'result', 'next_date']],
  ['appts', 'appt_appointment', ['appt_no', 'project', 'appt_time', 'status', 'sync_status']],
  ['platformAppts', 'appt_platform_order', ['platform', 'platform_order_no', 'project', 'accept_status']],
  ['arrivals', 'appt_arrival', ['arrival_no', 'arrival_time', 'is_scheduled']],
  ['redemptions', 'treat_redemption', ['redemption_no', 'platform', 'order_no', 'coupon_code', 'redeem_time', 'result', 'sync_status']],
  ['conversions', 'treat_conversion', ['conversion_no', 'plan_desc', 'communicate_time', 'result', 'amount_range', 'reject_reason']],
  ['followPlans', 'follow_plan', ['plan_no', 'project', 'plan_date', 'point', 'risk_level', 'status']],
  ['followRecords', 'follow_record', ['contact_time', 'recovery', 'education', 'result_type']],
  ['revisits', 'follow_revisit', ['revisit_no', 'origin_record_no', 'revisit_time', 'confirm_result', 'reason']],
  ['wheelNeeds', 'wheel_demand', ['demand_no', 'specialty', 'patient_count', 'hope_date', 'description', 'status']],
  ['wheelOffers', 'wheel_offer', ['offer_date', 'time_slot', 'service_scope', 'occupied']],
  ['wheelArranges', 'wheel_arrangement', ['arrange_no', 'arrange_date', 'status']],
  ['wheelResults', 'wheel_result', ['actual_date', 'patient_count', 'projects', 'abnormal', 'finished']],
  ['stockLogs', 'stock_transaction', ['tx_no', 'tx_type', 'qty', 'batch', 'occurred_at']],
  ['replenish', 'stock_replenish', ['apply_no', 'material_code', 'apply_qty', 'hope_date', 'status', 'reject_reason']],
  ['purchases', 'purchase_order', ['po_no', 'supplier', 'po_date', 'amount', 'status']],
  ['acceptances', 'stock_acceptance', ['accept_no', 'received_qty', 'batch', 'expire_date', 'quality_result', 'difference']],
  ['periods', 'perf_period', ['period_month', 'rule_version', 'completeness', 'status']],
  ['perfResults', 'perf_doctor_result', ['score', 'amount', 'basis', 'rule_version', 'status']],
  ['assessResults', 'perf_shop_assessment', ['arrival_rate', 'convert_rate', 'follow_rate', 'score', 'rule_version', 'status']],
  ['objections', 'perf_objection', ['objection_no', 'item', 'reason', 'evidence', 'handling', 'status']],
  ['adjustments', 'perf_adjustment', ['item', 'before_value', 'after_value', 'reason', 'basis']],
  ['confirmations', 'perf_confirmation', ['confirmed_at', 'opinion', 'locked']],
  ['logs', 'sys_operation_log', ['action', 'detail', 'occurred_at']]
];

// 演示模式：先清空业务表再整批写入，保证与前端 state 一致
async function syncToBusinessTables(state) {
  for (const [key, table] of TABLE_MAP) {
    await pool.query('DELETE FROM ' + table);
    const rows = state[key] || [];
    if (!rows.length) continue;
    const cols = TABLE_MAP.find(m => m[0] === key)[2];
    const place = cols.map(() => '?').join(',');
    const sql = 'INSERT INTO ' + table + ' (' + cols.join(',') + ') VALUES (' + place + ')';
    for (const r of rows) {
      const vals = cols.map(c => {
        const v = r[c];
        return v === undefined || v === null || v === '' ? null : v;
      });
      try { await pool.query(sql, vals); } catch (e) { /* 单条脏数据不阻断整批 */ }
    }
  }
}

async function readState() {
  const [rows] = await pool.query('SELECT state_json FROM app_state WHERE id = 1');
  if (rows.length && rows[0].state_json) {
    try { return JSON.parse(rows[0].state_json); } catch (e) { return {}; }
  }
  return {};
}
async function writeState(state) {
  await pool.query(
    'INSERT INTO app_state (id, state_json, updated_at) VALUES (1, ?, NOW()) ON DUPLICATE KEY UPDATE state_json = VALUES(state_json), updated_at = NOW()',
    [JSON.stringify(state)]
  );
  await syncToBusinessTables(state);
}

app.get('/api/health', async (req, res) => {
  try { await pool.query('SELECT 1'); res.json({ ok: true, storage: 'mysql', db: DB.database, time: new Date().toISOString() }); }
  catch (e) { res.status(500).json({ ok: false, error: e.message }); }
});

app.get('/api/state', async (req, res) => {
  try { res.json({ ok: true, state: await readState() }); }
  catch (e) { res.status(500).json({ ok: false, error: e.message }); }
});

app.put('/api/state', async (req, res) => {
  try {
    const state = req.body && req.body.state;
    if (!state || typeof state !== 'object') return res.status(400).json({ ok: false, error: 'invalid state' });
    await writeState(state);
    res.json({ ok: true, syncedTables: TABLE_MAP.length, savedAt: new Date().toISOString() });
  } catch (e) { res.status(500).json({ ok: false, error: e.message }); }
});

// 患者端：读取指定患者的预约、券码、随访、复诊（数据来自云数据库）
app.get('/api/patient/:patientId', async (req, res) => {
  try {
    const state = await readState();
    const pid = req.params.patientId;
    const norm = (v) => v === pid || v === 'P00' + pid.slice(-3) || String(v).toUpperCase().endsWith(pid.toUpperCase());
    const data = {
      appts: (state.appts || []).filter(r => norm(r.patientId)).map(r => ({
        id: r.id, date: r.date, time: r.time,
        shop: (state.shops || []).find(s => s.id === r.shopId) || r.shopId,
        project: r.project, doctor: r.doctorId, status: r.status
      })),
      coupons: (state.redemptions || []).filter(r => norm(r.patientId)).map(r => ({
        id: r.id, name: r.project, code: r.coupon || r.couponCode,
        shop: r.shopId, expire: '2026-12-31', status: r.result === '核销成功' ? '已核销' : '未使用'
      })),
      follows: (state.followPlans || []).filter(r => norm(r.patientId)).map(r => ({
        id: r.id, project: r.project, date: r.date,
        nurse: r.nurse, point: r.point, status: r.status
      })),
      revisits: (state.revisits || []).filter(r => norm(r.patientId)).map(r => ({
        id: r.id, project: r.origin || r.project, date: r.date,
        doctor: r.doctorId, shop: r.shopId, status: r.status
      }))
    };
    res.json({ ok: true, patientId: pid, data });
  } catch (e) { res.status(500).json({ ok: false, error: e.message }); }
});

// 患者端：提交预约，写入云数据库（appt_appointment 业务表）
app.post('/api/patient/:patientId/booking', async (req, res) => {
  try {
    const b = req.body || {};
    if (!b.id || !b.date || !b.time) return res.status(400).json({ ok: false, error: 'missing fields' });
    const state = await readState();
    state.appts = state.appts || [];
    // 幂等：同一预约编号不重复插入
    if (!state.appts.some(a => a.id === b.id)) {
      state.appts.unshift({
        id: b.id, patientId: req.params.patientId, date: b.date, time: b.time,
        shop: b.shop, shopId: b.shop, project: b.project,
        doctor: b.doctor, doctorId: b.doctor, status: b.status || '待到店',
        appt_no: b.id, appt_time: (b.date || '') + ' ' + (b.time || ''), sync_status: '已同步'
      });
      await writeState(state);
    }
    res.json({ ok: true, apptId: b.id, message: '预约已写入云数据库' });
  } catch (e) { res.status(500).json({ ok: false, error: e.message }); }
});

app.get('/api/db/tables', async (req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT table_name AS name, table_rows AS rows FROM information_schema.tables WHERE table_schema = ? ORDER BY table_name",
      [DB.database]
    );
    res.json({ ok: true, tables: rows });
  } catch (e) { res.status(500).json({ ok: false, error: e.message }); }
});

app.post('/api/mock/lsy', (req, res) => {
  res.json({ ok: true, mock: true, echo: req.body, message: '轻松牙医接口模拟返回（演示环境）', time: new Date().toISOString() });
});

app.listen(PORT, () => console.log('Qibei API running on ' + PORT + ' (MySQL: ' + DB.host + '/' + DB.database + ')'));
