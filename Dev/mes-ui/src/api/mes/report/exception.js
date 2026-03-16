import request from '@/utils/request'

// 查询异常统计列表
export function listExceptionStats(query) {
  return request({
    url: '/mes/report/exception/list',
    method: 'get',
    params: query
  })
}

// 导出异常统计
export function exportExceptionStats(query) {
  return request({
    url: '/mes/report/exception/export',
    method: 'post',
    data: query,
    responseType: 'blob'
  })
}
