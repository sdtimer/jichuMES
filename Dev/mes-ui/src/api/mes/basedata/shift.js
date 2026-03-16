import request from '@/utils/request'

// 查询班次列表
export function listShift(query) {
  return request({
    url: '/mes/basedata/shift/list',
    method: 'get',
    params: query
  })
}

// 查询班次详细
export function getShift(id) {
  return request({
    url: '/mes/basedata/shift/' + id,
    method: 'get'
  })
}

// 新增班次
export function addShift(data) {
  return request({
    url: '/mes/basedata/shift',
    method: 'post',
    data: data
  })
}

// 修改班次
export function updateShift(data) {
  return request({
    url: '/mes/basedata/shift',
    method: 'put',
    data: data
  })
}

// 删除班次
export function delShift(id) {
  return request({
    url: '/mes/basedata/shift/' + id,
    method: 'delete'
  })
}

// 查询班次下拉列表
export function optionsShift() {
  return request({
    url: '/mes/basedata/shift/optionselect',
    method: 'get'
  })
}
