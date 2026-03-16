package com.ruoyi.web.controller.mes.quality;

import java.util.List;
import javax.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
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
import com.ruoyi.quality.domain.MesQualityCheck;
import com.ruoyi.quality.service.IMesQualityCheckService;

/**
 * 质检记录操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/quality/check")
public class MesQualityCheckController extends BaseController
{
    @Autowired
    private IMesQualityCheckService checkService;

    /**
     * 获取质检记录列表
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:check:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesQualityCheck check)
    {
        startPage();
        List<MesQualityCheck> list = checkService.selectCheckList(check);
        return getDataTable(list);
    }

    @Log(title = "质检记录", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:quality:check:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesQualityCheck check)
    {
        List<MesQualityCheck> list = checkService.selectCheckList(check);
        ExcelUtil<MesQualityCheck> util = new ExcelUtil<MesQualityCheck>(MesQualityCheck.class);
        util.exportExcel(response, list, "质检记录数据");
    }

    /**
     * 根据质检ID获取详细信息（含明细）
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:check:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(checkService.selectCheckById(id));
    }

    /**
     * 根据工单ID获取质检记录列表
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:check:list')")
    @GetMapping(value = "/wo/{woId}")
    public AjaxResult listByWo(@PathVariable Long woId)
    {
        return success(checkService.selectByWoId(woId));
    }

    /**
     * 新增质检记录
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:check:add')")
    @Log(title = "质检记录", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody MesQualityCheck check)
    {
        check.setCreateBy(getUsername());
        return toAjax(checkService.createCheck(check));
    }

    /**
     * 删除质检记录
     */
    @PreAuthorize("@ss.hasPermi('mes:quality:check:remove')")
    @Log(title = "质检记录", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(checkService.deleteCheckByIds(ids));
    }
}
