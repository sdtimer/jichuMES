import request from '@/utils/request'

// 查询异常记录列表
export function listException(query) {
  return request({
    url: '/mes/quality/exception/list',
    method: 'get',
    params: query
  })
}

// 查询异常记录详细
export function getException(id) {
  return request({
    url: '/mes/quality/exception/' + id,
    method: 'get'
  })
}

// 查询未关闭的异常列表
export function listOpenExceptions() {
  return request({
    url: '/mes/quality/exception/open',
    method: 'get'
  })
}

// 上报异常
export function addException(data) {
  return request({
    url: '/mes/quality/exception',
    method: 'post',
    data: data
  })
}

// 分配处理人
export function assignException(data) {
  return request({
    url: '/mes/quality/exception/assign',
    method: 'put',
    data: data
  })
}

// 处理异常
export function handleException(data) {
  return request({
    url: '/mes/quality/exception/handle',
    method: 'put',
    data: data
  })
}

// 关闭异常
export function closeException(id) {
  return request({
    url: '/mes/quality/exception/close/' + id,
    method: 'put'
  })
}

// 删除异常记录
export function delException(id) {
  return request({
    url: '/mes/quality/exception/' + id,
    method: 'delete'
  })
}
