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
import com.ruoyi.basedata.domain.MesCustomer;
import com.ruoyi.basedata.service.IMesCustomerService;

/**
 * 客户信息操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/basedata/customer")
public class MesCustomerController extends BaseController
{
    @Autowired
    private IMesCustomerService customerService;

    /**
     * 获取客户列表
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:customer:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesCustomer customer)
    {
        startPage();
        List<MesCustomer> list = customerService.selectCustomerList(customer);
        return getDataTable(list);
    }

    @Log(title = "客户管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:basedata:customer:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesCustomer customer)
    {
        List<MesCustomer> list = customerService.selectCustomerList(customer);
        ExcelUtil<MesCustomer> util = new ExcelUtil<MesCustomer>(MesCustomer.class);
        util.exportExcel(response, list, "客户数据");
    }

    /**
     * 根据客户ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:customer:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(customerService.selectCustomerById(id));
    }

    /**
     * 新增客户
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:customer:add')")
    @Log(title = "客户管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesCustomer customer)
    {
        if (!customerService.checkCustomerCodeUnique(customer))
        {
            return error("新增客户'" + customer.getCustomerName() + "'失败，客户编码已存在");
        }
        customer.setCreateBy(getUsername());
        return toAjax(customerService.insertCustomer(customer));
    }

    /**
     * 修改客户
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:customer:edit')")
    @Log(title = "客户管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesCustomer customer)
    {
        if (!customerService.checkCustomerCodeUnique(customer))
        {
            return error("修改客户'" + customer.getCustomerName() + "'失败，客户编码已存在");
        }
        customer.setUpdateBy(getUsername());
        return toAjax(customerService.updateCustomer(customer));
    }

    /**
     * 删除客户
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:customer:remove')")
    @Log(title = "客户管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(customerService.deleteCustomerByIds(ids));
    }
}
