package com.ruoyi.basedata.service;

import java.util.List;
import com.ruoyi.basedata.domain.MesWorkshop;

/**
 * 车间信息 服务层
 * 
 * @author liansu
 */
public interface IMesWorkshopService
{
    /**
     * 查询车间列表
     */
    public List<MesWorkshop> selectWorkshopList(MesWorkshop workshop);

    /**
     * 查询所有车间
     */
    public List<MesWorkshop> selectWorkshopAll();

    /**
     * 通过车间ID查询车间信息
     */
    public MesWorkshop selectWorkshopById(Long id);

    /**
     * 校验车间编码是否唯一
     */
    public boolean checkWorkshopCodeUnique(MesWorkshop workshop);

    /**
     * 新增车间
     */
    public int insertWorkshop(MesWorkshop workshop);

    /**
     * 修改车间
     */
    public int updateWorkshop(MesWorkshop workshop);

    /**
     * 批量删除车间
     */
    public int deleteWorkshopByIds(Long[] ids);
}
