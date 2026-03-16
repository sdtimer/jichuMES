package com.ruoyi.web.controller.mes.basedata;

import java.util.List;
import javax.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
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
import com.ruoyi.basedata.domain.MesProductionLine;
import com.ruoyi.basedata.service.IMesProductionLineService;

/**
 * 生产线信息操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/basedata/line")
public class MesProductionLineController extends BaseController
{
    @Autowired
    private IMesProductionLineService lineService;

    /**
     * 获取生产线列表
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:line:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesProductionLine line)
    {
        startPage();
        List<MesProductionLine> list = lineService.selectLineList(line);
        return getDataTable(list);
    }

    @Log(title = "生产线管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:basedata:line:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesProductionLine line)
    {
        List<MesProductionLine> list = lineService.selectLineList(line);
        ExcelUtil<MesProductionLine> util = new ExcelUtil<MesProductionLine>(MesProductionLine.class);
        util.exportExcel(response, list, "生产线数据");
    }

    /**
     * 根据生产线ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:line:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(lineService.selectLineById(id));
    }

    /**
     * 新增生产线
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:line:add')")
    @Log(title = "生产线管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesProductionLine line)
    {
        if (!lineService.checkLineCodeUnique(line))
        {
            return error("新增生产线'" + line.getLineName() + "'失败，生产线编码已存在");
        }
        line.setCreateBy(getUsername());
        return toAjax(lineService.insertLine(line));
    }

    /**
     * 修改生产线
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:line:edit')")
    @Log(title = "生产线管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesProductionLine line)
    {
        if (!lineService.checkLineCodeUnique(line))
        {
            return error("修改生产线'" + line.getLineName() + "'失败，生产线编码已存在");
        }
        line.setUpdateBy(getUsername());
        return toAjax(lineService.updateLine(line));
    }

    /**
     * 删除生产线
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:line:remove')")
    @Log(title = "生产线管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(lineService.deleteLineByIds(ids));
    }

    /**
     * 获取生产线选择框列表
     */
    @GetMapping("/optionselect")
    public AjaxResult optionselect()
    {
        List<MesProductionLine> lines = lineService.selectLineAll();
        return success(lines);
    }
}
