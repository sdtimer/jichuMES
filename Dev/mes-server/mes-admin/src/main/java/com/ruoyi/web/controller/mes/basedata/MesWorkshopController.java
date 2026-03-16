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
import com.ruoyi.basedata.domain.MesWorkshop;
import com.ruoyi.basedata.service.IMesWorkshopService;

/**
 * 车间信息操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/basedata/workshop")
public class MesWorkshopController extends BaseController
{
    @Autowired
    private IMesWorkshopService workshopService;

    /**
     * 获取车间列表
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:workshop:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesWorkshop workshop)
    {
        startPage();
        List<MesWorkshop> list = workshopService.selectWorkshopList(workshop);
        return getDataTable(list);
    }

    @Log(title = "车间管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:basedata:workshop:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesWorkshop workshop)
    {
        List<MesWorkshop> list = workshopService.selectWorkshopList(workshop);
        ExcelUtil<MesWorkshop> util = new ExcelUtil<MesWorkshop>(MesWorkshop.class);
        util.exportExcel(response, list, "车间数据");
    }

    /**
     * 根据车间ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:workshop:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(workshopService.selectWorkshopById(id));
    }

    /**
     * 新增车间
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:workshop:add')")
    @Log(title = "车间管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesWorkshop workshop)
    {
        if (!workshopService.checkWorkshopCodeUnique(workshop))
        {
            return error("新增车间'" + workshop.getWorkshopName() + "'失败，车间编码已存在");
        }
        workshop.setCreateBy(getUsername());
        return toAjax(workshopService.insertWorkshop(workshop));
    }

    /**
     * 修改车间
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:workshop:edit')")
    @Log(title = "车间管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesWorkshop workshop)
    {
        if (!workshopService.checkWorkshopCodeUnique(workshop))
        {
            return error("修改车间'" + workshop.getWorkshopName() + "'失败，车间编码已存在");
        }
        workshop.setUpdateBy(getUsername());
        return toAjax(workshopService.updateWorkshop(workshop));
    }

    /**
     * 删除车间
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:workshop:remove')")
    @Log(title = "车间管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(workshopService.deleteWorkshopByIds(ids));
    }

    /**
     * 获取车间选择框列表
     */
    @GetMapping("/optionselect")
    public AjaxResult optionselect()
    {
        List<MesWorkshop> workshops = workshopService.selectWorkshopAll();
        return success(workshops);
    }
}
