# -*- coding: utf-8 -*-
"""生成启贝口腔患者端小程序的 5 个页面（wxml/js/json/wxss）"""
import os

BASE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "miniprogram", "pages")

PAGES = {
    "home": {
        "title": "启贝口腔",
        "wxml": """<view class="hero">
  <view class="brand"><view class="badge">🦷</view>启贝口腔</view>
  <p>连锁运营管理系统 · 患者服务</p>
  <view class="u"><text>陈女士 · 138****1024</text><text>总部旗舰店</text></view>
</view>
<view class="card">
  <view class="grid4">
    <view bindtap="go" data-url="/pages/appts/appts"><view class="entry-icon">📅</view><view class="entry-text">我的预约</view></view>
    <view bindtap="go" data-url="/pages/coupons/coupons"><view class="entry-icon">🎟️</view><view class="entry-text">套餐券码</view></view>
    <view bindtap="go" data-url="/pages/follow/follow"><view class="entry-icon">💬</view><view class="entry-text">诊后随访</view></view>
    <view bindtap="go" data-url="/pages/mine/mine"><view class="entry-icon">🔁</view><view class="entry-text">复诊提醒</view></view>
  </view>
</view>
<view class="card">
  <view class="card-title">我的就诊概览</view>
  <view class="grid4">
    <view><text class="stat-num">{{appts.length}}</text><text class="stat-label">全部预约</text></view>
    <view><text class="stat-num">{{pending}}</text><text class="stat-label">待到店</text></view>
    <view><text class="stat-num">{{unused}}</text><text class="stat-label">可用券</text></view>
    <view><text class="stat-num">{{followPending}}</text><text class="stat-label">待随访</text></view>
  </view>
</view>
<view class="card" wx:if="{{next}}">
  <view class="card-title">最近预约</view>
  <view class="item-title">{{next.project}} <text class="tag tag-warn">{{next.status}}</text></view>
  <text class="item-sub">{{next.date}} {{next.time}} · {{next.shop}}</text>
  <text class="item-sub">主诊：{{next.doctor}} 医生</text>
</view>
<view class="card"><view class="card-title">温馨提示</view>
  <view class="muted">请在预约时间前 10 分钟到店；如需变更就诊时间，请联系门店客服。本端仅提供信息查询，不提供自助预约与改约。</view>
</view>""",
        "js": """const app = getApp()
Page({
  data: { appts: [], coupons: [], follows: [], pending: 0, unused: 0, followPending: 0, next: null },
  onShow() {
    const s = app.getState()
    const pending = s.appts.filter(a => a.status === '待到店')
    const next = pending.slice().sort((a, b) => a.date.localeCompare(b.date))[0]
    this.setData({
      appts: s.appts, coupons: s.coupons, follows: s.follows,
      pending: pending.length,
      unused: s.coupons.filter(c => c.status === '未使用').length,
      followPending: s.follows.filter(f => f.status === '待执行').length,
      next: next || null
    })
  },
  go(e) { wx.navigateTo({ url: e.currentTarget.dataset.url }) }
})""",
    },
    "appts": {
        "title": "我的预约",
        "wxml": """<view class="card"><view class="card-title">我的预约 <text class="muted">共 {{appts.length}} 条</text></view>
  <view class="list-item" wx:for="{{appts}}" wx:key="id">
    <view class="item-title">{{item.project}} <text class="tag {{item.status === '待到店' ? 'tag-warn' : 'tag-gray'}}">{{item.status}}</text></view>
    <text class="item-sub">{{item.date}} {{item.time}} · {{item.shop}}</text>
    <text class="item-sub">主诊：{{item.doctor}} 医生 · 编号 {{item.id}}</text>
  </view>
</view>
<view class="card"><view class="muted">如需改约或取消，请致电门店客服。本端不提供自助改约。</view></view>""",
        "js": """const app = getApp()
Page({ data: { appts: [] }, onShow() { this.setData({ appts: app.getState().appts }) } })""",
    },
    "coupons": {
        "title": "套餐券码",
        "wxml": """<view class="card"><view class="card-title">套餐券码 <text class="muted">出示券码由前台核销</text></view>
  <view class="coupon {{item.status === '已核销' ? 'used' : ''}}" wx:for="{{coupons}}" wx:key="id">
    <view class="row between"><text class="name">{{item.name}}</text><text class="tag">{{item.status}}</text></view>
    <view class="code">{{item.code}}</view>
    <view class="meta">适用门店：{{item.shop}} · 有效期至 {{item.expire}}</view>
  </view>
</view>""",
        "js": """const app = getApp()
Page({ data: { coupons: [] }, onShow() { this.setData({ coupons: app.getState().coupons }) } })""",
    },
    "follow": {
        "title": "诊后随访",
        "wxml": """<view class="card"><view class="card-title">诊后随访</view>
  <view class="list-item" wx:for="{{follows}}" wx:key="id">
    <view class="item-title">{{item.project}} <text class="tag {{item.status === '待执行' ? 'tag-warn' : ''}}">{{item.status}}</text></view>
    <text class="item-sub">{{item.date}} · 责任护士 {{item.nurse}}</text>
    <text class="item-sub">随访要点：{{item.point}}</text>
  </view>
</view>
<view class="card"><view class="card-title">随访结果确认</view>
  <view class="muted">医护人员登记结果后，您将在此查看。如有异常，责任医生会第一时间联系您。</view>
  <button class="btn btn-ghost" style="margin-top:20rpx" bindtap="ack">我已查看随访要点</button>
</view>""",
        "js": """const app = getApp()
Page({
  data: { follows: [] },
  onShow() { this.setData({ follows: app.getState().follows }) },
  ack() { wx.showToast({ title: '已确认查看', icon: 'success' }) }
})""",
    },
    "mine": {
        "title": "我的",
        "wxml": """<view class="card"><view class="card-title">个人信息</view>
  <view class="list-item"><text class="muted">姓名</text><text>陈女士</text></view>
  <view class="list-item"><text class="muted">手机号</text><text>138****1024</text></view>
  <view class="list-item"><text class="muted">所属门店</text><text>总部旗舰店</text></view>
  <view class="list-item"><text class="muted">患者编号</text><text>P001</text></view>
</view>
<view class="card"><view class="card-title">复诊提醒</view>
  <view class="list-item" wx:for="{{revisits}}" wx:key="id">
    <view class="item-title">{{item.project}} <text class="tag">{{item.status}}</text></view>
    <text class="item-sub">建议复诊：{{item.date}} · {{item.doctor}} 医生</text>
    <text class="item-sub">门店：{{item.shop}}</text>
  </view>
</view>
<view class="card"><view class="card-title">隐私与授权</view>
  <view class="muted">您的信息仅用于就诊服务与诊后随访，不会对外公开。</view>
</view>
<button class="btn btn-ghost" style="margin:24rpx" bindtap="reset">重置演示数据</button>""",
        "js": """const app = getApp()
Page({
  data: { revisits: [] },
  onShow() { this.setData({ revisits: app.getState().revisits }) },
  reset() {
    app.setState(app.seed())
    wx.showToast({ title: '已重置', icon: 'success' })
    this.setData({ revisits: app.getState().revisits })
  }
})""",
    },
}

for name, cfg in PAGES.items():
    d = os.path.join(BASE, name)
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, name + ".wxml"), "w", encoding="utf-8") as f:
        f.write(cfg["wxml"])
    with open(os.path.join(d, name + ".js"), "w", encoding="utf-8") as f:
        f.write(cfg["js"])
    with open(os.path.join(d, name + ".json"), "w", encoding="utf-8") as f:
        f.write('{ "navigationBarTitleText": "%s" }\n' % cfg["title"])
    with open(os.path.join(d, name + ".wxss"), "w", encoding="utf-8") as f:
        f.write("/* %s 页面样式，全局样式见 app.wxss */\n" % cfg["title"])

print("generated", len(PAGES), "pages at", BASE)
