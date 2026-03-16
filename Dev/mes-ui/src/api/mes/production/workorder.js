import request from '@/utils/request'

// 查询工单列表
export function listWorkOrder(query) {
  return request({
    url: '/mes/production/workorder/list',
    method: 'get',
    params: query
  })
}

// 查询工单详细
export function getWorkOrder(id) {
  return request({
    url: '/mes/production/workorder/' + id,
    method: 'get'
  })
}

// 根据订单ID查询工单列表
export function listByOrder(orderId) {
  return request({
    url: '/mes/production/workorder/order/' + orderId,
    method: 'get'
  })
}

// 新增工单
export function addWorkOrder(data) {
  return request({
    url: '/mes/production/workorder',
    method: 'post',
    data: data
  })
}

// 修改工单
export function updateWorkOrder(data) {
  return request({
    url: '/mes/production/workorder',
    method: 'put',
    data: data
  })
}

// 删除工单
export function delWorkOrder(id) {
  return request({
    url: '/mes/production/workorder/' + id,
    method: 'delete'
  })
}

// 派工
export function dispatchWorkOrder(data) {
  return request({
    url: '/mes/production/workorder/dispatch',
    method: 'put',
    data: data
  })
}

// 撤回派工
export function recallWorkOrder(id) {
  return request({
    url: '/mes/production/workorder/recall/' + id,
    method: 'put'
  })
}

// 开始生产
export function startWorkOrder(id) {
  return request({
    url: '/mes/production/workorder/start/' + id,
    method: 'put'
  })
}

// 暂停生产
export function pauseWorkOrder(id) {
  return request({
    url: '/mes/production/workorder/pause/' + id,
    method: 'put'
  })
}

// 恢复生产
export function resumeWorkOrder(id) {
  return request({
    url: '/mes/production/workorder/resume/' + id,
    method: 'put'
  })
}

// 完工
export function completeWorkOrder(id) {
  return request({
    url: '/mes/production/workorder/complete/' + id,
    method: 'put'
  })
}

// 关闭工单
export function closeWorkOrder(id) {
  return request({
    url: '/mes/production/workorder/close/' + id,
    method: 'put'
  })
}
