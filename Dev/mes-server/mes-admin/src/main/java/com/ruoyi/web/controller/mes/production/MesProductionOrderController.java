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
import com.ruoyi.production.domain.MesProductionOrder;
import com.ruoyi.production.service.IMesProductionOrderService;

/**
 * 生产订单操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/production/order")
public class MesProductionOrderController extends BaseController
{
    @Autowired
    private IMesProductionOrderService orderService;

    /**
     * 获取生产订单列表
     */
    @PreAuthorize("@ss.hasPermi('mes:production:order:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesProductionOrder order)
    {
        startPage();
        List<MesProductionOrder> list = orderService.selectOrderList(order);
        return getDataTable(list);
    }

    @Log(title = "生产订单", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:production:order:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesProductionOrder order)
    {
        List<MesProductionOrder> list = orderService.selectOrderList(order);
        ExcelUtil<MesProductionOrder> util = new ExcelUtil<MesProductionOrder>(MesProductionOrder.class);
        util.exportExcel(response, list, "生产订单数据");
    }

    /**
     * 根据订单ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:production:order:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(orderService.selectOrderById(id));
    }

    /**
     * 新增生产订单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:order:add')")
    @Log(title = "生产订单", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesProductionOrder order)
    {
        order.setCreateBy(getUsername());
        return toAjax(orderService.createOrder(order));
    }

    /**
     * 修改生产订单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:order:edit')")
    @Log(title = "生产订单", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesProductionOrder order)
    {
        order.setUpdateBy(getUsername());
        return toAjax(orderService.updateOrder(order));
    }

    /**
     * 删除生产订单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:order:remove')")
    @Log(title = "生产订单", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(orderService.deleteOrderByIds(ids));
    }

    /**
     * 下发生产订单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:order:edit')")
    @Log(title = "生产订单", businessType = BusinessType.UPDATE)
    @PutMapping("/release/{id}")
    public AjaxResult release(@PathVariable Long id)
    {
        return toAjax(orderService.releaseOrder(id));
    }

    /**
     * 关闭生产订单
     */
    @PreAuthorize("@ss.hasPermi('mes:production:order:edit')")
    @Log(title = "生产订单", businessType = BusinessType.UPDATE)
    @PutMapping("/close/{id}")
    public AjaxResult close(@PathVariable Long id)
    {
        return toAjax(orderService.closeOrder(id));
    }
}
