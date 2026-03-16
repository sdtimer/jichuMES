import request from '@/utils/request'

// 查询生产订单列表
export function listOrder(query) {
  return request({
    url: '/mes/production/order/list',
    method: 'get',
    params: query
  })
}

// 查询生产订单详细
export function getOrder(id) {
  return request({
    url: '/mes/production/order/' + id,
    method: 'get'
  })
}

// 新增生产订单
export function addOrder(data) {
  return request({
    url: '/mes/production/order',
    method: 'post',
    data: data
  })
}

// 修改生产订单
export function updateOrder(data) {
  return request({
    url: '/mes/production/order',
    method: 'put',
    data: data
  })
}

// 删除生产订单
export function delOrder(id) {
  return request({
    url: '/mes/production/order/' + id,
    method: 'delete'
  })
}

// 下发生产订单
export function releaseOrder(id) {
  return request({
    url: '/mes/production/order/release/' + id,
    method: 'put'
  })
}

// 关闭生产订单
export function closeOrder(id) {
  return request({
    url: '/mes/production/order/close/' + id,
    method: 'put'
  })
}
