package com.ruoyi.basedata.mapper;

import java.util.List;
import com.ruoyi.basedata.domain.MesProductionLine;

/**
 * 生产线信息 数据层
 * 
 * @author liansu
 */
public interface MesProductionLineMapper
{
    /**
     * 查询生产线列表
     * 
     * @param line 生产线信息
     * @return 生产线集合
     */
    public List<MesProductionLine> selectLineList(MesProductionLine line);

    /**
     * 查询所有生产线
     * 
     * @return 生产线列表
     */
    public List<MesProductionLine> selectLineAll();

    /**
     * 通过生产线ID查询生产线信息
     * 
     * @param id 生产线ID
     * @return 生产线信息
     */
    public MesProductionLine selectLineById(Long id);

    /**
     * 校验生产线编码是否唯一
     * 
     * @param lineCode 生产线编码
     * @return 生产线信息
     */
    public MesProductionLine checkLineCodeUnique(String lineCode);

    /**
     * 查询车间下的生产线数量
     * 
     * @param workshopId 车间ID
     * @return 结果
     */
    public int countLineByWorkshopId(Long workshopId);

    /**
     * 新增生产线
     * 
     * @param line 生产线信息
     * @return 结果
     */
    public int insertLine(MesProductionLine line);

    /**
     * 修改生产线
     * 
     * @param line 生产线信息
     * @return 结果
     */
    public int updateLine(MesProductionLine line);

    /**
     * 批量删除生产线
     * 
     * @param ids 需要删除的生产线ID
     * @return 结果
     */
    public int deleteLineByIds(Long[] ids);
}
