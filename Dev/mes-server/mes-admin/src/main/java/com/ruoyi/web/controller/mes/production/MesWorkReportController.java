package com.ruoyi.web.controller.mes.production;

import java.util.List;
import javax.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.production.domain.MesWorkReport;
import com.ruoyi.production.service.IMesWorkReportService;

/**
 * 报工记录操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/production/report")
public class MesWorkReportController extends BaseController
{
    @Autowired
    private IMesWorkReportService reportService;

    /**
     * 获取报工记录列表
     */
    @PreAuthorize("@ss.hasPermi('mes:production:report:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesWorkReport report)
    {
        startPage();
        List<MesWorkReport> list = reportService.selectReportList(report);
        return getDataTable(list);
    }

    @Log(title = "报工记录", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:production:report:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesWorkReport report)
    {
        List<MesWorkReport> list = reportService.selectReportList(report);
        ExcelUtil<MesWorkReport> util = new ExcelUtil<MesWorkReport>(MesWorkReport.class);
        util.exportExcel(response, list, "报工记录数据");
    }

    /**
     * 根据报工ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:production:report:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(reportService.selectReportById(id));
    }

    /**
     * 根据工单ID获取报工记录
     */
    @PreAuthorize("@ss.hasPermi('mes:production:report:list')")
    @GetMapping(value = "/wo/{woId}")
    public AjaxResult listByWo(@PathVariable Long woId)
    {
        return success(reportService.selectByWoId(woId));
    }

    /**
     * 提交报工
     */
    @PreAuthorize("@ss.hasPermi('mes:production:report:add')")
    @Log(title = "报工记录", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesWorkReport report)
    {
        report.setCreateBy(getUsername());
        return toAjax(reportService.submitReport(report));
    }
}
