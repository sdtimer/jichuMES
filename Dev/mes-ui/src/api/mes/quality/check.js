import request from '@/utils/request'

// 查询质检记录列表
export function listCheck(query) {
  return request({
    url: '/mes/quality/check/list',
    method: 'get',
    params: query
  })
}

// 查询质检记录详细（含明细）
export function getCheck(id) {
  return request({
    url: '/mes/quality/check/' + id,
    method: 'get'
  })
}

// 根据工单ID查询质检记录
export function listByWo(woId) {
  return request({
    url: '/mes/quality/check/wo/' + woId,
    method: 'get'
  })
}

// 新增质检记录
export function addCheck(data) {
  return request({
    url: '/mes/quality/check',
    method: 'post',
    data: data
  })
}

// 删除质检记录
export function delCheck(id) {
  return request({
    url: '/mes/quality/check/' + id,
    method: 'delete'
  })
}
