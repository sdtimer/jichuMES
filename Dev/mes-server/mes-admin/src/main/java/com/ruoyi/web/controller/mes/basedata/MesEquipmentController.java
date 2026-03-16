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
import com.ruoyi.basedata.domain.MesEquipment;
import com.ruoyi.basedata.service.IMesEquipmentService;

/**
 * 设备信息操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/basedata/equipment")
public class MesEquipmentController extends BaseController
{
    @Autowired
    private IMesEquipmentService equipmentService;

    /**
     * 获取设备列表
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:equipment:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesEquipment equipment)
    {
        startPage();
        List<MesEquipment> list = equipmentService.selectEquipmentList(equipment);
        return getDataTable(list);
    }

    @Log(title = "设备管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:basedata:equipment:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesEquipment equipment)
    {
        List<MesEquipment> list = equipmentService.selectEquipmentList(equipment);
        ExcelUtil<MesEquipment> util = new ExcelUtil<MesEquipment>(MesEquipment.class);
        util.exportExcel(response, list, "设备数据");
    }

    /**
     * 根据设备ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:equipment:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(equipmentService.selectEquipmentById(id));
    }

    /**
     * 新增设备
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:equipment:add')")
    @Log(title = "设备管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesEquipment equipment)
    {
        if (!equipmentService.checkEquipCodeUnique(equipment))
        {
            return error("新增设备'" + equipment.getEquipName() + "'失败，设备编码已存在");
        }
        equipment.setCreateBy(getUsername());
        return toAjax(equipmentService.insertEquipment(equipment));
    }

    /**
     * 修改设备
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:equipment:edit')")
    @Log(title = "设备管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesEquipment equipment)
    {
        if (!equipmentService.checkEquipCodeUnique(equipment))
        {
            return error("修改设备'" + equipment.getEquipName() + "'失败，设备编码已存在");
        }
        equipment.setUpdateBy(getUsername());
        return toAjax(equipmentService.updateEquipment(equipment));
    }

    /**
     * 删除设备
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:equipment:remove')")
    @Log(title = "设备管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(equipmentService.deleteEquipmentByIds(ids));
    }
}
