// 启贝口腔患者端小程序 · 全局逻辑
App({
  globalData: {
    // 部署到阿里云并配置合法域名后，把这里改成 https://你的域名/api
    apiBase: '',
    user: { name: '陈女士', tel: '138****1024', patientId: 'P001', shop: '总院' }
  },
  // 固定登录账号（密码统一 123456，课程演示用）
  accounts: {
    patient01: { pass: '123456', name: '陈女士', tel: '138****1024', patientId: 'P001', shop: '总院' },
    patient02: { pass: '123456', name: '王先生', tel: '139****7788', patientId: 'P002', shop: '东城院区' }
  },
  // 不做自动登录：每次启动清除登录态
  onLaunch() {
    wx.removeStorageSync('qb_logged_user');
    const seed = this.seed();
    const cached = wx.getStorageSync('qb_patient_state');
    if (!cached || !cached.appts || !cached.appts.length) {
      wx.setStorageSync('qb_patient_state', seed);
    }
  },
  isLogged() { return !!wx.getStorageSync('qb_logged_user'); },
  login(user, pass) {
    const u = (user || '').trim().toLowerCase();
    const acc = this.accounts[u];
    if (!acc) return { ok: false, msg: '账号不存在' };
    if (acc.pass !== (pass || '').trim()) return { ok: false, msg: '密码错误' };
    this.globalData.user = { name: acc.name, tel: acc.tel, patientId: acc.patientId, shop: acc.shop };
    wx.setStorageSync('qb_logged_user', JSON.stringify(this.globalData.user));
    this.fetchCloud();
    return { ok: true };
  },
  logout() {
    wx.removeStorageSync('qb_logged_user');
    wx.reLaunch({ url: '/pages/login/login' });
  },
  // 从阿里云数据库拉取真实数据；配置 apiBase 后自动生效，否则用本地演示数据
  fetchCloud() {
    const base = this.globalData.apiBase;
    if (!base) return; // 未配置域名时使用本地演示数据
    wx.request({
      url: base + '/patient/P001',
      method: 'GET',
      success: (res) => {
        if (res.statusCode === 200 && res.data && res.data.ok && res.data.data) {
          const d = res.data.data;
          this.setState({
            appts: d.appts || [], coupons: d.coupons || [],
            follows: d.follows || [], revisits: d.revisits || []
          });
          const pages = getCurrentPages();
          pages.forEach(p => p.onShow && p.onShow());
        }
      },
      fail: () => { /* 网络不可达时保留本地演示数据 */ }
    });
  },
  getState() {
    return wx.getStorageSync('qb_patient_state') || this.seed();
  },
  setState(s) {
    wx.setStorageSync('qb_patient_state', s);
  },
  // 新增预约：写入本地状态，并推送到云数据库
  addBooking(appt) {
    const state = this.getState();
    state.appts = state.appts || [];
    state.appts.unshift(appt);
    this.setState(state);
    const base = this.globalData.apiBase;
    if (base) {
      wx.request({
        url: base + '/patient/P001/booking',
        method: 'POST',
        data: appt,
        fail: () => {}
      });
    }
  },
  seed() {
    const shift = (n) => { const d = new Date(); d.setDate(d.getDate() + n);
      return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'); };
    return {
      appts: [
        { id: 'AP011', date: shift(2), time: '10:30', shop: '总院', project: '种植修复复查', doctor: '郝寒冬', status: '待到店' },
        { id: 'AP007', date: shift(-6), time: '14:00', shop: '东城院区', project: '洁牙', doctor: '张晓', status: '已到店' }
      ],
      coupons: [
        { id: 'CP001', name: '洁牙护理套餐', code: '8823006', shop: '总院', expire: '2026-12-31', status: '未使用' },
        { id: 'CP002', name: '儿童涂氟套餐', code: '8823017', shop: '东城院区', expire: '2026-10-31', status: '已核销' }
      ],
      follows: [
        { id: 'FP004', project: '种植修复', date: shift(1), nurse: '护士-王慧', point: '观察创口愈合情况', status: '待执行' }
      ],
      revisits: [
        { id: 'RV003', project: '树脂充填', date: shift(9), doctor: '李明远', shop: '总院', status: '已确认' }
      ]
    };
  }
});
