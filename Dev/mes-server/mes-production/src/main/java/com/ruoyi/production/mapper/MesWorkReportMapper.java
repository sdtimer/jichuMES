package com.ruoyi.production.mapper;

import java.util.List;
import com.ruoyi.production.domain.MesWorkReport;

/**
 * 报工记录 数据层
 * 
 * @author liansu
 */
public interface MesWorkReportMapper
{
    /**
     * 查询报工记录列表
     * 
     * @param report 报工记录信息
     * @return 报工记录集合
     */
    public List<MesWorkReport> selectReportList(MesWorkReport report);

    /**
     * 通过报工ID查询报工记录
     * 
     * @param id 报工ID
     * @return 报工记录信息
     */
    public MesWorkReport selectReportById(Long id);

    /**
     * 根据工单ID查询报工记录
     * 
     * @param woId 工单ID
     * @return 报工记录列表
     */
    public List<MesWorkReport> selectByWoId(Long woId);

    /**
     * 统计工单的报工记录数量
     * 
     * @param woId 工单ID
     * @return 报工记录数量
     */
    public int countByWoId(Long woId);

    /**
     * 新增报工记录
     * 
     * @param report 报工记录信息
     * @return 结果
     */
    public int insertReport(MesWorkReport report);

    /**
     * 修改报工记录
     * 
     * @param report 报工记录信息
     * @return 结果
     */
    public int updateReport(MesWorkReport report);

    /**
     * 批量删除报工记录
     * 
     * @param ids 需要删除的报工ID
     * @return 结果
     */
    public int deleteReportByIds(Long[] ids);
}
