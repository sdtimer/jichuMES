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
import com.ruoyi.basedata.domain.MesShift;
import com.ruoyi.basedata.service.IMesShiftService;

/**
 * 班次信息操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/basedata/shift")
public class MesShiftController extends BaseController
{
    @Autowired
    private IMesShiftService shiftService;

    /**
     * 获取班次列表
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:shift:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesShift shift)
    {
        startPage();
        List<MesShift> list = shiftService.selectShiftList(shift);
        return getDataTable(list);
    }

    @Log(title = "班次管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:basedata:shift:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesShift shift)
    {
        List<MesShift> list = shiftService.selectShiftList(shift);
        ExcelUtil<MesShift> util = new ExcelUtil<MesShift>(MesShift.class);
        util.exportExcel(response, list, "班次数据");
    }

    /**
     * 根据班次ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:shift:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(shiftService.selectShiftById(id));
    }

    /**
     * 新增班次
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:shift:add')")
    @Log(title = "班次管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesShift shift)
    {
        if (!shiftService.checkShiftCodeUnique(shift))
        {
            return error("新增班次'" + shift.getShiftName() + "'失败，班次编码已存在");
        }
        shift.setCreateBy(getUsername());
        return toAjax(shiftService.insertShift(shift));
    }

    /**
     * 修改班次
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:shift:edit')")
    @Log(title = "班次管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesShift shift)
    {
        if (!shiftService.checkShiftCodeUnique(shift))
        {
            return error("修改班次'" + shift.getShiftName() + "'失败，班次编码已存在");
        }
        shift.setUpdateBy(getUsername());
        return toAjax(shiftService.updateShift(shift));
    }

    /**
     * 删除班次
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:shift:remove')")
    @Log(title = "班次管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(shiftService.deleteShiftByIds(ids));
    }

    /**
     * 获取班次选择框列表
     */
    @GetMapping("/optionselect")
    public AjaxResult optionselect()
    {
        List<MesShift> shifts = shiftService.selectShiftAll();
        return success(shifts);
    }
}
