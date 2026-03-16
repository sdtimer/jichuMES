package com.ruoyi.report.service;

import com.ruoyi.report.domain.DailyReportDTO;
import com.ruoyi.report.domain.DailyReportVO;
import com.ruoyi.report.domain.DashboardVO;
import com.ruoyi.report.domain.ExceptionStatsDTO;
import com.ruoyi.report.domain.ExceptionStatsVO;
import com.ruoyi.report.domain.MonthlyReportDTO;
import com.ruoyi.report.domain.MonthlyReportVO;

import java.math.BigDecimal;
import java.util.List;

/**
 * 数据分析报表服务接口
 */
public interface IMesReportService {

    /**
     * 获取生产看板数据
     *
     * @param lineId 产线ID
     * @return 看板数据
     */
    DashboardVO getDashboardData(Long lineId);

    /**
     * 获取日产量报表
     *
     * @param dto 查询参数
     * @return 日报表列表
     */
    List<DailyReportVO> getDailyReport(DailyReportDTO dto);

    /**
     * 获取月产量报表
     *
     * @param dto 查询参数
     * @return 月报表列表
     */
    List<MonthlyReportVO> getMonthlyReport(MonthlyReportDTO dto);

    /**
     * 获取异常统计数据
     *
     * @param dto 查询参数
     * @return 异常统计列表
     */
    List<ExceptionStatsVO> getExceptionStats(ExceptionStatsDTO dto);

    /**
     * 计算合格率
     *
     * @param qualified 合格数量
     * @param total 总数量
     * @return 合格率(百分比)
     */
    BigDecimal calculateQualifiedRate(int qualified, int total);
}
