const app = getApp()
Page({ data: { appts: [] }, onShow() {if (!app.isLogged()) { wx.reLaunch({ url: '/pages/login/login' }); return; } this.setData({ appts: app.getState().appts }) } })