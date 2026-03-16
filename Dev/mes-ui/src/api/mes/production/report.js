import request from '@/utils/request'

// 查询报工记录列表
export function listReport(query) {
  return request({
    url: '/mes/production/report/list',
    method: 'get',
    params: query
  })
}

// 查询报工记录详细
export function getReport(id) {
  return request({
    url: '/mes/production/report/' + id,
    method: 'get'
  })
}

// 根据工单ID查询报工记录
export function listByWo(woId) {
  return request({
    url: '/mes/production/report/wo/' + woId,
    method: 'get'
  })
}

// 提交报工
export function addReport(data) {
  return request({
    url: '/mes/production/report',
    method: 'post',
    data: data
  })
}
