package com.ruoyi.basedata.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.basedata.domain.MesEquipment;
import com.ruoyi.basedata.mapper.MesEquipmentMapper;
import com.ruoyi.basedata.service.IMesEquipmentService;
import com.ruoyi.common.utils.StringUtils;

/**
 * 设备信息 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesEquipmentServiceImpl implements IMesEquipmentService
{
    @Autowired
    private MesEquipmentMapper equipmentMapper;

    @Override
    public List<MesEquipment> selectEquipmentList(MesEquipment equipment)
    {
        return equipmentMapper.selectEquipmentList(equipment);
    }

    @Override
    public MesEquipment selectEquipmentById(Long id)
    {
        return equipmentMapper.selectEquipmentById(id);
    }

    @Override
    public boolean checkEquipCodeUnique(MesEquipment equipment)
    {
        Long id = StringUtils.isNull(equipment.getId()) ? -1L : equipment.getId();
        MesEquipment info = equipmentMapper.checkEquipCodeUnique(equipment.getEquipCode());
        if (StringUtils.isNotNull(info) && info.getId().longValue() != id.longValue())
        {
            return false;
        }
        return true;
    }

    @Override
    public int insertEquipment(MesEquipment equipment)
    {
        return equipmentMapper.insertEquipment(equipment);
    }

    @Override
    public int updateEquipment(MesEquipment equipment)
    {
        return equipmentMapper.updateEquipment(equipment);
    }

    @Override
    public int deleteEquipmentByIds(Long[] ids)
    {
        return equipmentMapper.deleteEquipmentByIds(ids);
    }
}
