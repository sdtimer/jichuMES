package com.ruoyi.basedata.mapper;

import java.util.List;
import com.ruoyi.basedata.domain.MesWorkshop;

/**
 * 车间信息 数据层
 * 
 * @author liansu
 */
public interface MesWorkshopMapper
{
    /**
     * 查询车间列表
     * 
     * @param workshop 车间信息
     * @return 车间集合
     */
    public List<MesWorkshop> selectWorkshopList(MesWorkshop workshop);

    /**
     * 查询所有车间
     * 
     * @return 车间列表
     */
    public List<MesWorkshop> selectWorkshopAll();

    /**
     * 通过车间ID查询车间信息
     * 
     * @param id 车间ID
     * @return 车间信息
     */
    public MesWorkshop selectWorkshopById(Long id);

    /**
     * 校验车间编码是否唯一
     * 
     * @param workshopCode 车间编码
     * @return 车间信息
     */
    public MesWorkshop checkWorkshopCodeUnique(String workshopCode);

    /**
     * 新增车间
     * 
     * @param workshop 车间信息
     * @return 结果
     */
    public int insertWorkshop(MesWorkshop workshop);

    /**
     * 修改车间
     * 
     * @param workshop 车间信息
     * @return 结果
     */
    public int updateWorkshop(MesWorkshop workshop);

    /**
     * 批量删除车间
     * 
     * @param ids 需要删除的车间ID
     * @return 结果
     */
    public int deleteWorkshopByIds(Long[] ids);
}
