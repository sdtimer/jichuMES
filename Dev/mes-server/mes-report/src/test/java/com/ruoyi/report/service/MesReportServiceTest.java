package com.ruoyi.report.service;

import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.report.domain.DailyReportDTO;
import com.ruoyi.report.domain.DailyReportVO;
import com.ruoyi.report.domain.DashboardVO;
import com.ruoyi.report.domain.ExceptionStatsDTO;
import com.ruoyi.report.domain.ExceptionStatsVO;
import com.ruoyi.report.domain.MonthlyReportDTO;
import com.ruoyi.report.domain.MonthlyReportVO;
import com.ruoyi.report.mapper.MesReportMapper;
import com.ruoyi.report.service.impl.MesReportServiceImpl;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * 数据分析报表服务单元测试
 * TDD模式：先写测试定义期望行为
 */
@ExtendWith(MockitoExtension.class)
public class MesReportServiceTest {

    @Mock
    private MesReportMapper reportMapper;

    @InjectMocks
    private MesReportServiceImpl reportService;

    /**
     * 测试用例1：获取生产看板数据
     * 验证看板返回的数据结构完整性
     */
    @Test
    public void testGetDashboardData() {
        // Given: 设置测试数据
        Long lineId = 1L;
        DashboardVO mockDashboard = new DashboardVO();
        mockDashboard.setLineId(lineId);
        mockDashboard.setLineName("挤出产线1");
        mockDashboard.setWorkOrderCode("WO20260213001");
        mockDashboard.setWorkOrderStatus("IN_PROGRESS");
        mockDashboard.setMaterialName("PE Pipe DN110");
        mockDashboard.setPlannedQty(500);
        mockDashboard.setCompletedQty(350);
        mockDashboard.setCompletionRate(new BigDecimal("70.00"));
        mockDashboard.setTodayQty(120);
        mockDashboard.setTodayLength(new BigDecimal("600.5"));
        mockDashboard.setTodayWeight(new BigDecimal("180.75"));
        mockDashboard.setQualifiedRate(new BigDecimal("95.00"));
        mockDashboard.setEquipmentOnlineCount(6);
        mockDashboard.setEquipmentTotalCount(7);
        mockDashboard.setPendingExceptionCount(2);

        when(reportMapper.getDashboardData(lineId)).thenReturn(mockDashboard);

        // When: 调用服务方法
        DashboardVO result = reportService.getDashboardData(lineId);

        // Then: 验证结果
        assertNotNull(result);
        assertEquals(lineId, result.getLineId());
        assertEquals("挤出产线1", result.getLineName());
        assertEquals("WO20260213001", result.getWorkOrderCode());
        assertEquals(500, result.getPlannedQty());
        assertEquals(350, result.getCompletedQty());
        assertNotNull(result.getCompletionRate());
        assertNotNull(result.getQualifiedRate());
        assertTrue(result.getEquipmentOnlineCount() <= result.getEquipmentTotalCount());

        verify(reportMapper).getDashboardData(lineId);
    }

    /**
     * 测试用例2：获取日产量报表
     * 验证日报表数据的准确性和完整性
     */
    @Test
    public void testGetDailyReport() {
        // Given: 设置查询参数
        DailyReportDTO dto = new DailyReportDTO();
        dto.setStartDate("2026-02-01");
        dto.setEndDate("2026-02-13");
        dto.setLineId(1L);

        DailyReportVO mockReport = new DailyReportVO();
        mockReport.setReportDate("2026-02-13");
        mockReport.setLineName("挤出产线1");
        mockReport.setMaterialName("PE Pipe DN110");
        mockReport.setPlannedQty(500);
        mockReport.setActualQty(480);
        mockReport.setActualLength(new BigDecimal("2400.0"));
        mockReport.setActualWeight(new BigDecimal("720.5"));
        mockReport.setQualifiedQty(456);
        mockReport.setDefectiveQty(24);
        mockReport.setQualifiedRate(new BigDecimal("95.00"));

        List<DailyReportVO> mockList = Arrays.asList(mockReport);
        when(reportMapper.getDailyReport(dto)).thenReturn(mockList);

        // When: 调用服务方法
        List<DailyReportVO> result = reportService.getDailyReport(dto);

        // Then: 验证结果
        assertNotNull(result);
        assertFalse(result.isEmpty());
        assertEquals(1, result.size());

        DailyReportVO first = result.get(0);
        assertEquals("2026-02-13", first.getReportDate());
        assertEquals(480, first.getActualQty());
        assertEquals(456 + 24, first.getActualQty()); // 合格+不合格=实际数量

        // 验证合格率计算: 456/480*100 = 95%
        BigDecimal expectedRate = new BigDecimal("95.00");
        assertEquals(0, expectedRate.compareTo(first.getQualifiedRate()));

        verify(reportMapper).getDailyReport(dto);
    }

    /**
     * 测试用例3：获取月产量报表
     * 验证月报表数据聚合正确性
     */
    @Test
    public void testGetMonthlyReport() {
        // Given: 设置查询参数
        MonthlyReportDTO dto = new MonthlyReportDTO();
        dto.setYearMonth("2026-02");
        dto.setLineId(1L);

        MonthlyReportVO mockReport = new MonthlyReportVO();
        mockReport.setYearMonth("2026-02");
        mockReport.setLineName("挤出产线1");
        mockReport.setMaterialName("PE Pipe DN110");
        mockReport.setTotalQty(12000);
        mockReport.setTotalLength(new BigDecimal("60000.0"));
        mockReport.setTotalWeight(new BigDecimal("18000.5"));
        mockReport.setTotalQualified(11400);
        mockReport.setTotalDefective(600);
        mockReport.setQualifiedRate(new BigDecimal("95.00"));
        mockReport.setWorkOrderCount(25);

        List<MonthlyReportVO> mockList = Arrays.asList(mockReport);
        when(reportMapper.getMonthlyReport(dto)).thenReturn(mockList);

        // When: 调用服务方法
        List<MonthlyReportVO> result = reportService.getMonthlyReport(dto);

        // Then: 验证结果
        assertNotNull(result);
        assertFalse(result.isEmpty());

        MonthlyReportVO first = result.get(0);
        assertEquals("2026-02", first.getYearMonth());
        assertEquals(12000, first.getTotalQty());
        assertEquals(25, first.getWorkOrderCount());

        // 验证数量一致性
        assertEquals(first.getTotalQty(), first.getTotalQualified() + first.getTotalDefective());

        verify(reportMapper).getMonthlyReport(dto);
    }

    /**
     * 测试用例4：获取异常统计数据
     * 验证异常统计聚合准确性
     */
    @Test
    public void testGetExceptionStats() {
        // Given: 设置查询参数
        ExceptionStatsDTO dto = new ExceptionStatsDTO();
        dto.setStartDate("2026-02-01");
        dto.setEndDate("2026-02-13");
        dto.setExceptionType("EQUIPMENT");

        ExceptionStatsVO mockStats = new ExceptionStatsVO();
        mockStats.setExceptionType("EQUIPMENT");
        mockStats.setExceptionLevel("HIGH");
        mockStats.setCount(15);
        mockStats.setAvgHandleTime(new BigDecimal("45.5")); // 平均45.5分钟
        mockStats.setMinHandleTime(new BigDecimal("10"));
        mockStats.setMaxHandleTime(new BigDecimal("120"));

        List<ExceptionStatsVO> mockList = Arrays.asList(mockStats);
        when(reportMapper.getExceptionStats(dto)).thenReturn(mockList);

        // When: 调用服务方法
        List<ExceptionStatsVO> result = reportService.getExceptionStats(dto);

        // Then: 验证结果
        assertNotNull(result);
        assertFalse(result.isEmpty());

        ExceptionStatsVO first = result.get(0);
        assertEquals("EQUIPMENT", first.getExceptionType());
        assertEquals(15, first.getCount());
        assertNotNull(first.getAvgHandleTime());

        // 验证时间范围逻辑
        assertTrue(first.getMinHandleTime().compareTo(first.getMaxHandleTime()) <= 0);
        assertTrue(first.getAvgHandleTime().compareTo(first.getMinHandleTime()) >= 0);
        assertTrue(first.getAvgHandleTime().compareTo(first.getMaxHandleTime()) <= 0);

        verify(reportMapper).getExceptionStats(dto);
    }

    /**
     * 测试用例5：看板数据为空时的处理
     */
    @Test
    public void testGetDashboardDataWhenEmpty() {
        // Given
        Long lineId = 999L; // 不存在的产线
        when(reportMapper.getDashboardData(lineId)).thenReturn(null);

        // When
        DashboardVO result = reportService.getDashboardData(lineId);

        // Then: 返回空对象而非null，避免NPE
        assertNotNull(result);
        assertEquals(lineId, result.getLineId());
        assertEquals(0, result.getTodayQty());
        assertEquals(0, result.getEquipmentOnlineCount());
    }

    /**
     * 测试用例6：日报表参数校验 - 日期范围限制
     */
    @Test
    public void testDailyReportDateRangeValidation() {
        // Given: 超过30天的日期范围
        DailyReportDTO dto = new DailyReportDTO();
        dto.setStartDate("2026-01-01");
        dto.setEndDate("2026-02-13"); // 超过30天

        // When & Then: 应该抛出参数异常
        assertThrows(ServiceException.class, () -> {
            reportService.getDailyReport(dto);
        });
    }

    @Test
    public void testDailyReportDateFormatValidation() {
        DailyReportDTO dto = new DailyReportDTO();
        dto.setStartDate("2026/01/01");
        dto.setEndDate("2026-02-13");

        assertThrows(ServiceException.class, () -> reportService.getDailyReport(dto));
    }

    /**
     * 测试用例7：计算合格率
     */
    @Test
    public void testCalculateQualifiedRate() {
        // Given
        int qualified = 456;
        int total = 480;

        // When
        BigDecimal rate = reportService.calculateQualifiedRate(qualified, total);

        // Then: 456/480*100 = 95.00%
        assertNotNull(rate);
        assertEquals(0, new BigDecimal("95.00").compareTo(rate));
    }

    /**
     * 测试用例8：计算合格率 - 除数为0的情况
     */
    @Test
    public void testCalculateQualifiedRateWithZero() {
        // Given
        int qualified = 0;
        int total = 0;

        // When
        BigDecimal rate = reportService.calculateQualifiedRate(qualified, total);

        // Then: 返回0而不是抛出异常
        assertNotNull(rate);
        assertEquals(0, BigDecimal.ZERO.compareTo(rate));
    }
}
