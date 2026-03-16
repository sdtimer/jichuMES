package com.ruoyi.web.controller.mes.quality;

import java.util.List;
import javax.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.quality.domain.MesException;
import com.ruoyi.quality.service.IMesExceptionService;

/**
 * 异常管理操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/quality/exception")
public class MesExceptionController extends BaseController
{
    @Autowired
    private IMesExceptionService exceptionService;

    /**
     * 获取异常记录列表
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesException exception)
    {
        startPage();
        List<MesException> list = exceptionService.selectExceptionList(exception);
        return getDataTable(list);
    }

    @Log(title = "异常管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesException exception)
    {
        List<MesException> list = exceptionService.selectExceptionList(exception);
        ExcelUtil<MesException> util = new ExcelUtil<MesException>(MesException.class);
        util.exportExcel(response, list, "异常记录数据");
    }

    /**
     * 根据异常ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(exceptionService.selectExceptionById(id));
    }

    /**
     * 获取未关闭的异常列表
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:list')")
    @GetMapping("/open")
    public AjaxResult openList()
    {
        return success(exceptionService.selectOpenExceptions());
    }

    /**
     * 上报异常
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:add')")
    @Log(title = "异常管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody MesException exception)
    {
        exception.setCreateBy(getUsername());
        return toAjax(exceptionService.reportException(exception));
    }

    /**
     * 分配处理人
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:edit')")
    @Log(title = "异常管理", businessType = BusinessType.UPDATE)
    @PutMapping("/assign")
    public AjaxResult assign(@RequestBody MesException exception)
    {
        return toAjax(exceptionService.assignException(exception));
    }

    /**
     * 处理异常
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:edit')")
    @Log(title = "异常管理", businessType = BusinessType.UPDATE)
    @PutMapping("/handle")
    public AjaxResult handle(@RequestBody MesException exception)
    {
        return toAjax(exceptionService.handleException(exception));
    }

    /**
     * 关闭异常
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:edit')")
    @Log(title = "异常管理", businessType = BusinessType.UPDATE)
    @PutMapping("/close/{id}")
    public AjaxResult close(@PathVariable Long id)
    {
        return toAjax(exceptionService.closeException(id));
    }

    /**
     * 删除异常记录
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:exception:remove')")
    @Log(title = "异常管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(exceptionService.deleteExceptionByIds(ids));
    }
}
