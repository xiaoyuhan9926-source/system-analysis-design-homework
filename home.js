const app = getApp()
Page({
  data: { appts: [], coupons: [], follows: [], pending: 0, unused: 0, followPending: 0, next: null },
  onShow() {if (!app.isLogged()) { wx.reLaunch({ url: '/pages/login/login' }); return; }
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
  switchTab(e) { wx.switchTab({ url: e.currentTarget.dataset.url }) },
  goBooking() { wx.navigateTo({ url: '/pages/booking/booking' }) }
})