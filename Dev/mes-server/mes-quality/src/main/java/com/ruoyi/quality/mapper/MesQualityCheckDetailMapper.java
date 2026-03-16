package com.ruoyi.quality.mapper;

import java.util.List;
import com.ruoyi.quality.domain.MesQualityCheckDetail;

/**
 * 质检明细Mapper接口
 * 
 * @author liansu
 */
public interface MesQualityCheckDetailMapper
{
    /**
     * 根据质检ID查询明细列表
     */
    public List<MesQualityCheckDetail> selectByCheckId(Long checkId);

    /**
     * 新增质检明细
     */
    public int insertDetail(MesQualityCheckDetail detail);

    /**
     * 批量新增质检明细
     */
    public int batchInsertDetails(List<MesQualityCheckDetail> details);

    /**
     * 根据质检ID删除明细
     */
    public int deleteByCheckId(Long checkId);

    /**
     * 根据质检ID批量删除明细
     */
    public int deleteByCheckIds(Long[] checkIds);
}
