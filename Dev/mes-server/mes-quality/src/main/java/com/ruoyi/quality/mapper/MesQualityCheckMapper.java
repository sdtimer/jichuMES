package com.ruoyi.quality.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.quality.domain.MesQualityCheck;

/**
 * 质检记录Mapper接口
 * 
 * @author liansu
 */
public interface MesQualityCheckMapper
{
    /**
     * 查询质检记录列表
     */
    public List<MesQualityCheck> selectCheckList(MesQualityCheck check);

    /**
     * 根据ID查询质检记录
     */
    public MesQualityCheck selectCheckById(Long id);

    /**
     * 根据工单ID查询质检记录
     */
    public List<MesQualityCheck> selectByWoId(Long woId);

    /**
     * 统计工单某类型质检记录数
     */
    public int countByWoAndType(@Param("woId") Long woId, @Param("checkType") String checkType);

    /**
     * 新增质检记录
     */
    public int insertCheck(MesQualityCheck check);

    /**
     * 修改质检记录
     */
    public int updateCheck(MesQualityCheck check);

    /**
     * 删除质检记录
     */
    public int deleteCheckById(Long id);

    /**
     * 批量删除质检记录
     */
    public int deleteCheckByIds(Long[] ids);

    /**
     * 统计质检记录总数
     */
    public int countAll();

    /**
     * 按结果统计质检记录数
     */
    public int countByResult(String result);
}
