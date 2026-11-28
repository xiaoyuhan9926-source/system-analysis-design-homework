# -*- coding: utf-8 -*-
"""把 patient.html 改成深空蓝主题，并加入完整的预约流程。"""
import re

P = r'C:/Users/12699/Desktop/系统分析与设计/WorkBuddy新版系统设计/qibei-system/web/patient.html'
s = open(P, encoding='utf-8').read()

NEW_CSS = '''<style>
*{box-sizing:border-box;-webkit-tap-highlight-color:transparent}
body{margin:0;background:#e8edf5;color:#1f2937;font-family:-apple-system,BlinkMacSystemFont,'Helvetica Neue','PingFang SC','Microsoft YaHei',sans-serif;font-size:14px;line-height:1.5}
#phone{max-width:430px;margin:0 auto;min-height:100vh;background:#f5f7fb;box-shadow:0 0 30px rgba(13,27,62,.12);position:relative;padding-bottom:64px}
.page{min-height:100vh;padding:12px 12px 30px}
.card{background:#fff;border-radius:12px;padding:15px;margin-bottom:12px;box-shadow:0 2px 10px rgba(13,27,62,.06)}
.card-title{font-size:15px;font-weight:700;color:#1d4ed8;margin-bottom:10px;display:flex;justify-content:space-between;align-items:center}
.muted,.small{color:#6b7280;font-size:12px}
.blue{color:#2563eb}.orange{color:#d97706}.red{color:#dc2626}
.row{display:flex;align-items:center}.between{justify-content:space-between}
.divider{height:1px;background:#eef2f5;margin:10px 0}
.tag{display:inline-block;padding:3px 8px;border-radius:999px;background:#dbeafe;color:#1d4ed8;font-size:11px;white-space:nowrap}
.tag-warn{background:#fef3c7;color:#b45309}.tag-gray{background:#f1f5f9;color:#64748b}.tag-red{background:#fee2e2;color:#b91c1c}
.tag-ok{background:#dcfce7;color:#15803d}
.btn{display:block;width:100%;border:none;border-radius:8px;padding:11px 0;text-align:center;font-size:14px;cursor:pointer;line-height:1.4}
.btn-primary{background:linear-gradient(135deg,#2563eb,#1d4ed8);color:#fff;box-shadow:0 4px 12px rgba(37,99,235,.25)}
.btn-ghost{background:#eff6ff;color:#2563eb;border:1px solid #bfdbfe}
.btn-sm{display:inline-block;width:auto;padding:6px 14px;font-size:12px;margin:6px 6px 0 0}
.grid{display:flex;flex-wrap:wrap}.grid-4>div{width:25%;box-sizing:border-box}
.entry{display:flex;flex-direction:column;align-items:center;justify-content:center;padding:12px 4px;cursor:pointer}
.entry-icon{width:44px;height:44px;border-radius:12px;background:#eff6ff;display:flex;align-items:center;justify-content:center;font-size:17px;color:#2563eb;font-weight:700;margin-bottom:6px}
.entry-text{font-size:12px;color:#374151}
.stat-num{font-size:22px;font-weight:700;color:#2563eb;display:block}.stat-label{font-size:11px;color:#6b7280}
.list-item{display:flex;align-items:center;justify-content:space-between;padding:11px 0;border-bottom:1px solid #eef2f5}
.list-item:last-child{border-bottom:none}
.item-title{font-size:14px;font-weight:600;display:block}.item-sub{font-size:12px;color:#6b7280;display:block;margin-top:4px}
/* 顶部 */
.hero{background:linear-gradient(135deg,#0d1b3e,#1d4ed8 62%,#3b82f6);color:#fff;border-radius:0 0 22px 22px;padding:20px 18px 26px;margin:-12px -12px 14px}
.hero .brand{display:flex;align-items:center;gap:10px;font-size:18px;font-weight:700}
.hero .badge{width:34px;height:34px;border-radius:9px;background:rgba(255,255,255,.16);display:flex;align-items:center;justify-content:center;font-weight:700}
.hero p{font-size:12px;opacity:.8;margin:6px 0 18px 44px}
.hero .u{display:flex;justify-content:space-between;align-items:center;font-size:12px;opacity:.9}
/* 底部导航 */
#tabbar{position:fixed;bottom:0;left:50%;transform:translateX(-50%);width:100%;max-width:430px;height:58px;background:#fff;border-top:1px solid #eef2f5;display:flex;z-index:10;box-shadow:0 -2px 12px rgba(13,27,62,.05)}
#tabbar div{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:11px;color:#6b7280;cursor:pointer;gap:2px}
#tabbar div.active{color:#2563eb;font-weight:600}
#tabbar .ti{font-size:18px;line-height:1}
/* 券 */
.coupon{background:linear-gradient(135deg,#1d4ed8,#3b82f6);color:#fff;border-radius:12px;padding:16px;margin-bottom:10px;position:relative;overflow:hidden}
.coupon.used{background:#e5e7eb;color:#6b7280}
.coupon::after{content:"";position:absolute;right:-20px;bottom:-30px;width:100px;height:100px;border-radius:50%;background:rgba(255,255,255,.08)}
.coupon .name{font-size:16px;font-weight:700}.coupon .code{font-size:20px;letter-spacing:3px;font-weight:700;margin:12px 0 6px}
.coupon .meta{font-size:11px;opacity:.85}
/* 表单 */
.form-item{margin-bottom:14px}
.form-item label{display:block;font-size:12px;color:#475569;margin-bottom:6px;font-weight:600}
.form-item input,.form-item select{width:100%;padding:11px 12px;border:1px solid #d6deeb;border-radius:8px;background:#fbfcfe;outline:none;color:#1f2937}
.form-item input:focus,.form-item select:focus{border-color:#2563eb;background:#fff;box-shadow:0 0 0 3px rgba(37,99,235,.1)}
.chips{display:flex;flex-wrap:wrap;gap:8px}
.chip{padding:8px 14px;border:1px solid #d6deeb;border-radius:999px;background:#fff;font-size:12px;color:#475569;cursor:pointer}
.chip.on{background:#2563eb;border-color:#2563eb;color:#fff}
/* 预约成功 */
.success{text-align:center;padding:26px 14px}
.success .mark{width:66px;height:66px;border-radius:50%;background:#dcfce7;color:#15803d;font-size:34px;display:flex;align-items:center;justify-content:center;margin:0 auto 14px}
.success h3{font-size:19px;color:#0d1b3e;margin-bottom:6px}
.success p{font-size:12px;color:#6b7280;margin-bottom:16px}
/* 登录 */
#login{min-height:100vh;display:flex;align-items:center;justify-content:center;background:linear-gradient(135deg,#0d1b3e,#1d4ed8);padding:24px}
#login .box{background:#fff;border-radius:16px;padding:30px 22px;width:100%;max-width:360px;box-shadow:0 20px 50px rgba(0,0,0,.25)}
#login h2{color:#1d4ed8;text-align:center;margin-bottom:6px}
#login input{width:100%;padding:11px;border:1px solid #d6deeb;border-radius:8px;margin:10px 0;outline:none}
#login input:focus{border-color:#2563eb}
</style>'''

s = re.sub(r'<style>.*?</style>', NEW_CSS, s, count=1, flags=re.S)

# 页面 tab 增加预约
s = s.replace('<div data-tab="appts"><span class="ti">📅</span>预约</div>',
              '<div data-tab="appts"><span class="ti">📅</span>预约</div>\n    <div data-tab="booking"><span class="ti">➕</span>预约挂号</div>')

open(P, 'w', encoding='utf-8').write(s)
print('CSS replaced, len', len(s))
print('booking tab added:', 'data-tab="booking"' in s)
