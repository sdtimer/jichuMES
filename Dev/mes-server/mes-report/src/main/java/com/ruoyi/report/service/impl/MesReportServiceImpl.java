package com.ruoyi.report.service.impl;

import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.report.domain.DailyReportDTO;
import com.ruoyi.report.domain.DailyReportVO;
import com.ruoyi.report.domain.DashboardVO;
import com.ruoyi.report.domain.ExceptionStatsDTO;
import com.ruoyi.report.domain.ExceptionStatsVO;
import com.ruoyi.report.domain.MonthlyReportDTO;
import com.ruoyi.report.domain.MonthlyReportVO;
import com.ruoyi.report.mapper.MesReportMapper;
import com.ruoyi.report.service.IMesReportService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.List;

/**
 * 数据分析报表服务实现
 */
@Service
public class MesReportServiceImpl implements IMesReportService {

    @Autowired
    private MesReportMapper reportMapper;

    @Override
    public DashboardVO getDashboardData(Long lineId) {
        DashboardVO dashboard = reportMapper.getDashboardData(lineId);
        if (dashboard == null) {
            // 返回空对象而非null，避免NPE
            dashboard = new DashboardVO();
            dashboard.setLineId(lineId);
        }
        return dashboard;
    }

    @Override
    public List<DailyReportVO> getDailyReport(DailyReportDTO dto) {
        // 参数校验：日期范围不超过30天
        validateDateRange(dto.getStartDate(), dto.getEndDate(), 30);
        return reportMapper.getDailyReport(dto);
    }

    @Override
    public List<MonthlyReportVO> getMonthlyReport(MonthlyReportDTO dto) {
        return reportMapper.getMonthlyReport(dto);
    }

    @Override
    public List<ExceptionStatsVO> getExceptionStats(ExceptionStatsDTO dto) {
        return reportMapper.getExceptionStats(dto);
    }

    @Override
    public BigDecimal calculateQualifiedRate(int qualified, int total) {
        if (total == 0) {
            return BigDecimal.ZERO;
        }
        BigDecimal rate = new BigDecimal(qualified)
                .multiply(new BigDecimal("100"))
                .divide(new BigDecimal(total), 2, RoundingMode.HALF_UP);
        return rate;
    }

    /**
     * 验证日期范围
     *
     * @param startDate 开始日期
     * @param endDate 结束日期
     * @param maxDays 最大天数
     */
    private void validateDateRange(String startDate, String endDate, int maxDays) {
        if (startDate == null || endDate == null) {
            return;
        }
        try {
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
            LocalDate start = LocalDate.parse(startDate, formatter);
            LocalDate end = LocalDate.parse(endDate, formatter);
            if (end.isBefore(start)) {
                throw new ServiceException("结束日期不能早于开始日期");
            }
            long days = ChronoUnit.DAYS.between(start, end);
            if (days > maxDays) {
                throw new ServiceException("日期范围不能超过" + maxDays + "天");
            }
        } catch (DateTimeParseException e) {
            throw new ServiceException("日期格式错误，应为yyyy-MM-dd");
        }
    }
}
