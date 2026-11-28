const app = getApp()
Page({
  data: { revisits: [] },
  onShow() {if (!app.isLogged()) { wx.reLaunch({ url: '/pages/login/login' }); return; } this.setData({ revisits: app.getState().revisits }) },
  reset() {
    app.setState(app.seed())
    wx.showToast({ title: '已重置', icon: 'success' })
    this.setData({ revisits: app.getState().revisits })
  },
  doLogout() {
    wx.showModal({
      title: '退出登录', content: '确定要退出当前账号吗？',
      success: (r) => { if (r.confirm) app.logout(); }
    })
  }
})