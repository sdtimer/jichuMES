package com.ruoyi.basedata.mapper;

import java.util.List;
import com.ruoyi.basedata.domain.MesEquipment;

/**
 * 设备信息 数据层
 * 
 * @author liansu
 */
public interface MesEquipmentMapper
{
    /**
     * 查询设备列表
     * 
     * @param equipment 设备信息
     * @return 设备集合
     */
    public List<MesEquipment> selectEquipmentList(MesEquipment equipment);

    /**
     * 通过设备ID查询设备信息
     * 
     * @param id 设备ID
     * @return 设备信息
     */
    public MesEquipment selectEquipmentById(Long id);

    /**
     * 校验设备编码是否唯一
     * 
     * @param equipCode 设备编码
     * @return 设备信息
     */
    public MesEquipment checkEquipCodeUnique(String equipCode);

    /**
     * 查询产线下的设备数量
     * 
     * @param lineId 产线ID
     * @return 结果
     */
    public int countEquipmentByLineId(Long lineId);

    /**
     * 新增设备
     * 
     * @param equipment 设备信息
     * @return 结果
     */
    public int insertEquipment(MesEquipment equipment);

    /**
     * 修改设备
     * 
     * @param equipment 设备信息
     * @return 结果
     */
    public int updateEquipment(MesEquipment equipment);

    /**
     * 批量删除设备
     * 
     * @param ids 需要删除的设备ID
     * @return 结果
     */
    public int deleteEquipmentByIds(Long[] ids);
}
