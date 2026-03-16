package com.ruoyi.basedata.service;

import java.util.List;
import com.ruoyi.basedata.domain.MesEquipment;

/**
 * 设备信息 服务层
 * 
 * @author liansu
 */
public interface IMesEquipmentService
{
    /**
     * 查询设备列表
     */
    public List<MesEquipment> selectEquipmentList(MesEquipment equipment);

    /**
     * 通过设备ID查询设备信息
     */
    public MesEquipment selectEquipmentById(Long id);

    /**
     * 校验设备编码是否唯一
     */
    public boolean checkEquipCodeUnique(MesEquipment equipment);

    /**
     * 新增设备
     */
    public int insertEquipment(MesEquipment equipment);

    /**
     * 修改设备
     */
    public int updateEquipment(MesEquipment equipment);

    /**
     * 批量删除设备
     */
    public int deleteEquipmentByIds(Long[] ids);
}
