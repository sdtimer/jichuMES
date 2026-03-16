package com.ruoyi.web.controller.mes.report;

import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.report.domain.DailyReportDTO;
import com.ruoyi.report.domain.DailyReportVO;
import com.ruoyi.report.domain.DashboardVO;
import com.ruoyi.report.domain.ExceptionStatsDTO;
import com.ruoyi.report.domain.ExceptionStatsVO;
import com.ruoyi.report.domain.MonthlyReportDTO;
import com.ruoyi.report.domain.MonthlyReportVO;
import com.ruoyi.report.service.IMesReportService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.servlet.http.HttpServletResponse;
import java.util.List;

/**
 * 数据分析报表控制器
 */
@Api("数据分析报表")
@RestController
@RequestMapping("/mes/report")
public class MesReportController extends BaseController {

    @Autowired
    private IMesReportService reportService;

    /**
     * 获取生产看板数据
     */
    @ApiOperation("生产看板")
    @PreAuthorize("@ss.hasPermi('mes:report:dashboard:query')")
    @GetMapping("/dashboard")
    public AjaxResult dashboard(Long lineId) {
        DashboardVO data = reportService.getDashboardData(lineId);
        return AjaxResult.success(data);
    }

    /**
     * 获取日产量报表列表
     */
    @ApiOperation("日产量报表列表")
    @PreAuthorize("@ss.hasPermi('mes:report:daily:query')")
    @GetMapping("/daily/list")
    public TableDataInfo dailyList(DailyReportDTO dto) {
        startPage();
        List<DailyReportVO> list = reportService.getDailyReport(dto);
        return getDataTable(list);
    }

    /**
     * 导出日产量报表
     */
    @ApiOperation("导出日产量报表")
    @PreAuthorize("@ss.hasPermi('mes:report:daily:export')")
    @Log(title = "日产量报表", businessType = BusinessType.EXPORT)
    @PostMapping("/daily/export")
    public void exportDaily(DailyReportDTO dto, HttpServletResponse response) {
        List<DailyReportVO> list = reportService.getDailyReport(dto);
        ExcelUtil<DailyReportVO> util = new ExcelUtil<>(DailyReportVO.class);
        util.exportExcel(response, list, "日产量报表");
    }

    /**
     * 获取月产量报表列表
     */
    @ApiOperation("月产量报表列表")
    @PreAuthorize("@ss.hasPermi('mes:report:monthly:query')")
    @GetMapping("/monthly/list")
    public TableDataInfo monthlyList(MonthlyReportDTO dto) {
        startPage();
        List<MonthlyReportVO> list = reportService.getMonthlyReport(dto);
        return getDataTable(list);
    }

    /**
     * 导出月产量报表
     */
    @ApiOperation("导出月产量报表")
    @PreAuthorize("@ss.hasPermi('mes:report:monthly:export')")
    @Log(title = "月产量报表", businessType = BusinessType.EXPORT)
    @PostMapping("/monthly/export")
    public void exportMonthly(MonthlyReportDTO dto, HttpServletResponse response) {
        List<MonthlyReportVO> list = reportService.getMonthlyReport(dto);
        ExcelUtil<MonthlyReportVO> util = new ExcelUtil<>(MonthlyReportVO.class);
        util.exportExcel(response, list, "月产量报表");
    }

    /**
     * 获取异常统计列表
     */
    @ApiOperation("异常统计列表")
    @PreAuthorize("@ss.hasPermi('mes:report:exception:query')")
    @GetMapping("/exception/list")
    public TableDataInfo exceptionList(ExceptionStatsDTO dto) {
        startPage();
        List<ExceptionStatsVO> list = reportService.getExceptionStats(dto);
        return getDataTable(list);
    }

    /**
     * 导出异常统计
     */
    @ApiOperation("导出异常统计")
    @PreAuthorize("@ss.hasPermi('mes:report:exception:export')")
    @Log(title = "异常统计", businessType = BusinessType.EXPORT)
    @PostMapping("/exception/export")
    public void exportException(ExceptionStatsDTO dto, HttpServletResponse response) {
        List<ExceptionStatsVO> list = reportService.getExceptionStats(dto);
        ExcelUtil<ExceptionStatsVO> util = new ExcelUtil<>(ExceptionStatsVO.class);
        util.exportExcel(response, list, "异常统计报表");
    }
}
