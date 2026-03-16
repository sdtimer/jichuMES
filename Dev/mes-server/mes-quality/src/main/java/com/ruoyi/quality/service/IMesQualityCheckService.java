package com.ruoyi.quality.service;

import java.util.List;
import com.ruoyi.quality.domain.MesQualityCheck;

/**
 * 质检记录Service接口
 * 
 * @author liansu
 */
public interface IMesQualityCheckService
{
    /**
     * 查询质检记录列表
     */
    public List<MesQualityCheck> selectCheckList(MesQualityCheck check);

    /**
     * 根据ID查询质检记录（含明细）
     */
    public MesQualityCheck selectCheckById(Long id);

    /**
     * 根据工单ID查询质检记录
     */
    public List<MesQualityCheck> selectByWoId(Long woId);

    /**
     * 创建质检记录
     */
    public int createCheck(MesQualityCheck check);

    /**
     * 删除质检记录
     */
    public int deleteCheckByIds(Long[] ids);

    /**
     * 根据ID删除单个质检记录
     */
    public int deleteCheckById(Long id);

    /**
     * 统计工单某类型质检记录数
     */
    public int countByWoAndType(Long woId, String checkType);

    /**
     * 统计质检记录总数
     */
    public int countAll();

    /**
     * 按结果统计质检记录数
     */
    public int countByResult(String result);
}
