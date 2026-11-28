const app = getApp();
Page({
  data: { user: '', pass: '', err: '' },
  onLoad() {
    // 已登录则直接进入首页（真机调试每次启动会清登录态，见 app.js onLaunch）
    if (app.isLogged && app.isLogged()) {
      wx.switchTab({ url: '/pages/home/home' });
    }
  },
  onUser(e) { this.setData({ user: e.detail.value, err: '' }); },
  onPass(e) { this.setData({ pass: e.detail.value, err: '' }); },
  fill(e) {
    const u = e.currentTarget.dataset.u;
    this.setData({ user: u, pass: '123456', err: '' });
  },
  doLogin() {
    const r = app.login(this.data.user, this.data.pass);
    if (!r.ok) { this.setData({ err: r.msg }); return; }
    wx.showToast({ title: '登录成功', icon: 'success' });
    setTimeout(() => wx.switchTab({ url: '/pages/home/home' }), 400);
  }
});
