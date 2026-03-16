import request from '@/utils/request'

// 查询月产量报表列表
export function listMonthlyReport(query) {
  return request({
    url: '/mes/report/monthly/list',
    method: 'get',
    params: query
  })
}

// 导出月产量报表
export function exportMonthlyReport(query) {
  return request({
    url: '/mes/report/monthly/export',
    method: 'post',
    data: query,
    responseType: 'blob'
  })
}
