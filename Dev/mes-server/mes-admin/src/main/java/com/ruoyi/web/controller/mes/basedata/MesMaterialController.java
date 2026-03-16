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
import com.ruoyi.basedata.domain.MesMaterial;
import com.ruoyi.basedata.service.IMesMaterialService;

/**
 * 物料信息操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/basedata/material")
public class MesMaterialController extends BaseController
{
    @Autowired
    private IMesMaterialService materialService;

    /**
     * 获取物料列表
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:material:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesMaterial material)
    {
        startPage();
        List<MesMaterial> list = materialService.selectMaterialList(material);
        return getDataTable(list);
    }

    @Log(title = "物料管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:basedata:material:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesMaterial material)
    {
        List<MesMaterial> list = materialService.selectMaterialList(material);
        ExcelUtil<MesMaterial> util = new ExcelUtil<MesMaterial>(MesMaterial.class);
        util.exportExcel(response, list, "物料数据");
    }

    /**
     * 根据物料ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:material:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(materialService.selectMaterialById(id));
    }

    /**
     * 新增物料
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:material:add')")
    @Log(title = "物料管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesMaterial material)
    {
        if (!materialService.checkMaterialCodeUnique(material))
        {
            return error("新增物料'" + material.getMaterialName() + "'失败，物料编码已存在");
        }
        material.setCreateBy(getUsername());
        return toAjax(materialService.insertMaterial(material));
    }

    /**
     * 修改物料
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:material:edit')")
    @Log(title = "物料管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesMaterial material)
    {
        if (!materialService.checkMaterialCodeUnique(material))
        {
            return error("修改物料'" + material.getMaterialName() + "'失败，物料编码已存在");
        }
        material.setUpdateBy(getUsername());
        return toAjax(materialService.updateMaterial(material));
    }

    /**
     * 删除物料
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:material:remove')")
    @Log(title = "物料管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(materialService.deleteMaterialByIds(ids));
    }
}
