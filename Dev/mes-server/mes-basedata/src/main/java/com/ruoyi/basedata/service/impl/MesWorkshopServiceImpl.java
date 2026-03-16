package com.ruoyi.basedata.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.basedata.domain.MesWorkshop;
import com.ruoyi.basedata.mapper.MesWorkshopMapper;
import com.ruoyi.basedata.mapper.MesProductionLineMapper;
import com.ruoyi.basedata.service.IMesWorkshopService;
import com.ruoyi.common.constant.UserConstants;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;

/**
 * 车间信息 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesWorkshopServiceImpl implements IMesWorkshopService
{
    @Autowired
    private MesWorkshopMapper workshopMapper;

    @Autowired
    private MesProductionLineMapper lineMapper;

    @Override
    public List<MesWorkshop> selectWorkshopList(MesWorkshop workshop)
    {
        return workshopMapper.selectWorkshopList(workshop);
    }

    @Override
    public List<MesWorkshop> selectWorkshopAll()
    {
        return workshopMapper.selectWorkshopAll();
    }

    @Override
    public MesWorkshop selectWorkshopById(Long id)
    {
        return workshopMapper.selectWorkshopById(id);
    }

    @Override
    public boolean checkWorkshopCodeUnique(MesWorkshop workshop)
    {
        Long id = StringUtils.isNull(workshop.getId()) ? -1L : workshop.getId();
        MesWorkshop info = workshopMapper.checkWorkshopCodeUnique(workshop.getWorkshopCode());
        if (StringUtils.isNotNull(info) && info.getId().longValue() != id.longValue())
        {
            return false;
        }
        return true;
    }

    @Override
    public int insertWorkshop(MesWorkshop workshop)
    {
        return workshopMapper.insertWorkshop(workshop);
    }

    @Override
    public int updateWorkshop(MesWorkshop workshop)
    {
        return workshopMapper.updateWorkshop(workshop);
    }

    @Override
    public int deleteWorkshopByIds(Long[] ids)
    {
        for (Long id : ids)
        {
            int count = lineMapper.countLineByWorkshopId(id);
            if (count > 0)
            {
                MesWorkshop workshop = workshopMapper.selectWorkshopById(id);
                throw new ServiceException(String.format("车间【%s】下存在生产线，不允许删除", workshop.getWorkshopName()));
            }
        }
        return workshopMapper.deleteWorkshopByIds(ids);
    }
}
