import request from '@/utils/request'

// 查询日产量报表列表
export function listDailyReport(query) {
  return request({
    url: '/mes/report/daily/list',
    method: 'get',
    params: query
  })
}

// 导出日产量报表
export function exportDailyReport(query) {
  return request({
    url: '/mes/report/daily/export',
    method: 'post',
    data: query,
    responseType: 'blob'
  })
}
