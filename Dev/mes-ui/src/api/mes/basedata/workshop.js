import request from '@/utils/request'

// 查询车间列表
export function listWorkshop(query) {
  return request({
    url: '/mes/basedata/workshop/list',
    method: 'get',
    params: query
  })
}

// 查询车间详细
export function getWorkshop(id) {
  return request({
    url: '/mes/basedata/workshop/' + id,
    method: 'get'
  })
}

// 新增车间
export function addWorkshop(data) {
  return request({
    url: '/mes/basedata/workshop',
    method: 'post',
    data: data
  })
}

// 修改车间
export function updateWorkshop(data) {
  return request({
    url: '/mes/basedata/workshop',
    method: 'put',
    data: data
  })
}

// 删除车间
export function delWorkshop(id) {
  return request({
    url: '/mes/basedata/workshop/' + id,
    method: 'delete'
  })
}

// 查询车间下拉列表
export function optionsWorkshop() {
  return request({
    url: '/mes/basedata/workshop/optionselect',
    method: 'get'
  })
}
