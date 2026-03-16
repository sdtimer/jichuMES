package com.ruoyi.basedata.service;

import java.util.List;
import com.ruoyi.basedata.domain.MesProductionLine;

/**
 * 生产线信息 服务层
 * 
 * @author liansu
 */
public interface IMesProductionLineService
{
    /**
     * 查询生产线列表
     */
    public List<MesProductionLine> selectLineList(MesProductionLine line);

    /**
     * 查询所有生产线
     */
    public List<MesProductionLine> selectLineAll();

    /**
     * 通过生产线ID查询生产线信息
     */
    public MesProductionLine selectLineById(Long id);

    /**
     * 校验生产线编码是否唯一
     */
    public boolean checkLineCodeUnique(MesProductionLine line);

    /**
     * 新增生产线
     */
    public int insertLine(MesProductionLine line);

    /**
     * 修改生产线
     */
    public int updateLine(MesProductionLine line);

    /**
     * 批量删除生产线
     */
    public int deleteLineByIds(Long[] ids);
}
