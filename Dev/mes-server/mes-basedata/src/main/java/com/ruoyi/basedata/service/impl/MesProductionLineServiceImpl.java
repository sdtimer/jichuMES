package com.ruoyi.basedata.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.basedata.domain.MesProductionLine;
import com.ruoyi.basedata.mapper.MesProductionLineMapper;
import com.ruoyi.basedata.mapper.MesEquipmentMapper;
import com.ruoyi.basedata.service.IMesProductionLineService;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;

/**
 * 生产线信息 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesProductionLineServiceImpl implements IMesProductionLineService
{
    @Autowired
    private MesProductionLineMapper lineMapper;

    @Autowired
    private MesEquipmentMapper equipmentMapper;

    @Override
    public List<MesProductionLine> selectLineList(MesProductionLine line)
    {
        return lineMapper.selectLineList(line);
    }

    @Override
    public List<MesProductionLine> selectLineAll()
    {
        return lineMapper.selectLineAll();
    }

    @Override
    public MesProductionLine selectLineById(Long id)
    {
        return lineMapper.selectLineById(id);
    }

    @Override
    public boolean checkLineCodeUnique(MesProductionLine line)
    {
        Long id = StringUtils.isNull(line.getId()) ? -1L : line.getId();
        MesProductionLine info = lineMapper.checkLineCodeUnique(line.getLineCode());
        if (StringUtils.isNotNull(info) && info.getId().longValue() != id.longValue())
        {
            return false;
        }
        return true;
    }

    @Override
    public int insertLine(MesProductionLine line)
    {
        return lineMapper.insertLine(line);
    }

    @Override
    public int updateLine(MesProductionLine line)
    {
        return lineMapper.updateLine(line);
    }

    @Override
    public int deleteLineByIds(Long[] ids)
    {
        for (Long id : ids)
        {
            int count = equipmentMapper.countEquipmentByLineId(id);
            if (count > 0)
            {
                MesProductionLine line = lineMapper.selectLineById(id);
                throw new ServiceException(String.format("产线【%s】下存在设备，不允许删除", line.getLineName()));
            }
        }
        return lineMapper.deleteLineByIds(ids);
    }
}
