# 启贝口腔连锁运营管理系统（课程设计演示）

基于《系统分析与设计》课程报告实现的演示系统：管理端网页 + 患者端网页 + 原生微信小程序，后端为 Node.js API + MySQL 8 数据库，已部署在阿里云 ECS，公网可直接访问。

![登录页预览](docs/登录页预览.png)

## 一、在线访问（推荐老师直接看这个）

| 入口 | 地址 |
|---|---|
| 管理端网页 | http://8.148.31.175/staff.html |
| 患者端网页 | http://8.148.31.175/patient.html |
| 后端健康检查 | http://8.148.31.175/api/health |

后端返回 `storage: mysql` / `db: qibei_ops`，表示数据来自真实的 MySQL 数据库，不是浏览器本地存储。

## 二、登录账号（密码统一 `123456`）

登录页有演示账号卡片，点击即可自动填入，无需手输。

**管理端 `/staff.html`**

| 用户名 | 姓名 | 角色 |
|---|---|---|
| admin | 郝寒冬 | 院长 / 总经理 |
| market | 林悦 | 市场专员 |
| service | 周敏 | 客服人员 |
| front | 吴静 | 前台人员 |
| doctor | 李明远 | 医生 |
| manager | 赵强 | 门店负责人 |

**患者端 `/patient.html` 与小程序**

| 用户名 | 姓名 | 门店 |
|---|---|---|
| patient01 | 陈女士 | 总院 |
| patient02 | 王先生 | 东城院区 |

系统**不自动登录**，每次打开都进入登录页；登录失败提示"账号或密码错误"。

## 三、项目结构

```
qibei-system/
├─ web/
│  ├─ staff.html     管理端：工作台 + 17 个业务页面（覆盖报告中的系统用例）
│  ├─ patient.html   患者端网页版：首页 / 预约 / 券码 / 随访 / 我的
│  └─ app.js         管理端逻辑：角色权限、CRUD、CSV 导出、业务动作
├─ miniprogram/      原生微信小程序（微信开发者工具直接导入即可运行）
│  └─ pages/         login / home / appts / booking / coupons / follow / mine
├─ server/
│  ├─ server.js      Express API：/api/state、/api/health、患者预约接口
│  ├─ schema.sql     MySQL 建表脚本（35 张表，按报告 7 个业务域）
│  ├─ Dockerfile     后端镜像
│  └─ package.json
├─ deploy/           Nginx 配置 + 阿里云 ECS 部署脚本
├─ docs/             患者端用例规约补充、部署清单、界面预览图
├─ docker-compose.yml
└─ 部署_照着做就行.md
```

## 四、本地查看（不部署也能看）

- 网页：直接用浏览器打开 `web/staff.html` 和 `web/patient.html`。`file://` 模式下使用浏览器本地存储，不连服务器。
- 小程序：打开微信开发者工具 → 导入项目 → 目录选 `miniprogram/` → AppID 选"测试号" → 点「编译」或「预览」扫码。未登录会自动跳转登录页；「我的」页可退出登录。
- 小程序真机联网需在 `miniprogram/app.js` 里把 `apiBase` 配置为已备案的 HTTPS 域名，未配置时使用内置演示数据。

## 五、技术实现

- 前端：原生 HTML / CSS / JavaScript，hash 路由，蓝色专业风格，支持 CSV 表格导出
- 小程序：原生微信小程序，固定账号校验 + 页面登录守卫 + 预约提交
- 后端：Node.js + Express，REST API，数据同步展开写入 25 张业务表
- 数据库：MySQL 8，库名 `qibei_ops`，演示账号 `qibei` / `qibei123456`
- 部署：Docker + Nginx，阿里云 ECS，安全组放行 80 端口

## 六、说明

- 所有患者姓名、电话、预约记录均为**虚构演示数据**，不含真实个人信息。
- 第三方平台接口（轻松牙医、美团/抖音等）为 Mock 预留，答辩时说明"接口已预留"。
- 业务规则（幂等键、状态流转、不可覆盖记录）体现在数据库唯一索引与前端逻辑中，可与报告 BR 规则对照。
