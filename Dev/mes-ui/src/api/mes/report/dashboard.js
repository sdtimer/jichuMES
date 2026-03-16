import request from '@/utils/request'

// 获取生产看板数据
export function getDashboard(lineId) {
  return request({
    url: '/mes/report/dashboard',
    method: 'get',
    params: { lineId }
  })
}
