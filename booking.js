const app = getApp()
Page({
  data: {
    projects: ['洁牙', '口腔检查', '树脂充填', '根管治疗', '种植修复复查', '儿童涂氟'],
    shops: ['总院', '东城院区', '江畔院区'],
    doctors: ['郝寒冬', '李明远', '张晓', '王敏'],
    times: ['09:00', '10:30', '14:00', '16:30'],
    projectIdx: 0, shopIdx: 0, doctorIdx: 0,
    date: '', today: '', time: '09:00',
    success: false, result: {}
  },
  onLoad() {if (!app.isLogged()) { wx.reLaunch({ url: '/pages/login/login' }); return; }
    const d = new Date()
    const today = d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0')
    const next = new Date(d.getTime() + 86400000)
    const tomorrow = next.getFullYear() + '-' + String(next.getMonth() + 1).padStart(2, '0') + '-' + String(next.getDate()).padStart(2, '0')
    this.setData({ today, date: tomorrow })
  },
  onProject(e) { this.setData({ projectIdx: e.detail.value }) },
  onShop(e) { this.setData({ shopIdx: e.detail.value }) },
  onDoctor(e) { this.setData({ doctorIdx: e.detail.value }) },
  onDate(e) { this.setData({ date: e.detail.value }) },
  onTime(e) { this.setData({ time: e.currentTarget.dataset.t }) },
  submit() {
    const d = this.data
    if (!d.date) { wx.showToast({ title: '请选择日期', icon: 'none' }); return }
    const appt = {
      id: 'AP' + String(Date.now()).slice(-6),
      date: d.date, time: d.time,
      shop: d.shops[d.shopIdx], project: d.projects[d.projectIdx],
      doctor: d.doctors[d.doctorIdx], status: '待到店'
    }
    // 写入本地状态（含云端同步）
    app.addBooking(appt)
    this.setData({ success: true, result: appt })
    wx.showToast({ title: '预约已提交', icon: 'success' })
  },
  goAppts() { wx.switchTab({ url: '/pages/appts/appts' }) }
})
