package com.ruoyi.basedata.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.basedata.domain.MesShift;
import com.ruoyi.basedata.mapper.MesShiftMapper;
import com.ruoyi.basedata.service.IMesShiftService;
import com.ruoyi.common.utils.StringUtils;

/**
 * 班次信息 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesShiftServiceImpl implements IMesShiftService
{
    @Autowired
    private MesShiftMapper shiftMapper;

    @Override
    public List<MesShift> selectShiftList(MesShift shift)
    {
        return shiftMapper.selectShiftList(shift);
    }

    @Override
    public List<MesShift> selectShiftAll()
    {
        return shiftMapper.selectShiftAll();
    }

    @Override
    public MesShift selectShiftById(Long id)
    {
        return shiftMapper.selectShiftById(id);
    }

    @Override
    public boolean checkShiftCodeUnique(MesShift shift)
    {
        Long id = StringUtils.isNull(shift.getId()) ? -1L : shift.getId();
        MesShift info = shiftMapper.checkShiftCodeUnique(shift.getShiftCode());
        if (StringUtils.isNotNull(info) && info.getId().longValue() != id.longValue())
        {
            return false;
        }
        return true;
    }

    @Override
    public int insertShift(MesShift shift)
    {
        return shiftMapper.insertShift(shift);
    }

    @Override
    public int updateShift(MesShift shift)
    {
        return shiftMapper.updateShift(shift);
    }

    @Override
    public int deleteShiftByIds(Long[] ids)
    {
        return shiftMapper.deleteShiftByIds(ids);
    }
}
