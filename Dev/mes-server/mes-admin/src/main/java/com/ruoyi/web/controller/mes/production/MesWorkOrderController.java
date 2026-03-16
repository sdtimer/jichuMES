package com.ruoyi.web.controller.mes.production;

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
import com.ruoyi.production.domain.MesWorkOrder;
import com.ruoyi.production.service.IMesWorkOrderService;

/**
 * 工单操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/production/workorder")
public class MesWorkOrderController extends BaseController
{
    @Autowired
    private IMesWorkOrderService workOrderService;

    /**
     * 获取工单列表
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesWorkOrder workOrder)
    {
        startPage();
        List<MesWorkOrder> list = workOrderService.selectWorkOrderList(workOrder);
        return getDataTable(list);
    }

    @Log(title = "工单管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesWorkOrder workOrder)
    {
        List<MesWorkOrder> list = workOrderService.selectWorkOrderList(workOrder);
        ExcelUtil<MesWorkOrder> util = new ExcelUtil<MesWorkOrder>(MesWorkOrder.class);
        util.exportExcel(response, list, "工单数据");
    }

    /**
     * 根据工单ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(workOrderService.selectWorkOrderById(id));
    }

    /**
     * 根据订单ID获取工单列表
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:list')")
    @GetMapping(value = "/order/{orderId}")
    public AjaxResult listByOrder(@PathVariable Long orderId)
    {
        return success(workOrderService.selectByOrderId(orderId));
    }

    /**
     * 新增工单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:add')")
    @Log(title = "工单管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesWorkOrder workOrder)
    {
        workOrder.setCreateBy(getUsername());
        return toAjax(workOrderService.createWorkOrder(workOrder));
    }

    /**
     * 修改工单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:edit')")
    @Log(title = "工单管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesWorkOrder workOrder)
    {
        workOrder.setUpdateBy(getUsername());
        return toAjax(workOrderService.updateWorkOrder(workOrder));
    }

    /**
     * 删除工单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:remove')")
    @Log(title = "工单管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(workOrderService.deleteWorkOrderByIds(ids));
    }

    /**
     * 派工
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:edit')")
    @Log(title = "工单管理", businessType = BusinessType.UPDATE)
    @PutMapping("/dispatch")
    public AjaxResult dispatch(@RequestBody MesWorkOrder workOrder)
    {
        workOrder.setDispatchBy(getUsername());
        return toAjax(workOrderService.dispatchWorkOrder(workOrder));
    }

    /**
     * 撤回派工
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:edit')")
    @Log(title = "工单管理", businessType = BusinessType.UPDATE)
    @PutMapping("/recall/{id}")
    public AjaxResult recall(@PathVariable Long id)
    {
        return toAjax(workOrderService.recallDispatch(id));
    }

    /**
     * 开始生产
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:edit')")
    @Log(title = "工单管理", businessType = BusinessType.UPDATE)
    @PutMapping("/start/{id}")
    public AjaxResult start(@PathVariable Long id)
    {
        return toAjax(workOrderService.startProduction(id));
    }

    /**
     * 暂停生产
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:edit')")
    @Log(title = "工单管理", businessType = BusinessType.UPDATE)
    @PutMapping("/pause/{id}")
    public AjaxResult pause(@PathVariable Long id)
    {
        return toAjax(workOrderService.pauseProduction(id));
    }

    /**
     * 恢复生产
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:edit')")
    @Log(title = "工单管理", businessType = BusinessType.UPDATE)
    @PutMapping("/resume/{id}")
    public AjaxResult resume(@PathVariable Long id)
    {
        return toAjax(workOrderService.resumeProduction(id));
    }

    /**
     * 完工
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:edit')")
    @Log(title = "工单管理", businessType = BusinessType.UPDATE)
    @PutMapping("/complete/{id}")
    public AjaxResult complete(@PathVariable Long id)
    {
        return toAjax(workOrderService.completeWorkOrder(id));
    }

    /**
     * 关闭工单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:workorder:edit')")
    @Log(title = "工单管理", businessType = BusinessType.UPDATE)
    @PutMapping("/close/{id}")
    public AjaxResult close(@PathVariable Long id)
    {
        return toAjax(workOrderService.closeWorkOrder(id));
    }
}
