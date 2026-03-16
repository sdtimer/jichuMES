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
import com.ruoyi.basedata.domain.MesEmployee;
import com.ruoyi.basedata.service.IMesEmployeeService;

/**
 * 员工信息操作处理
 * 
 * @author liansu
 */
@RestController
@RequestMapping("/mes/basedata/employee")
public class MesEmployeeController extends BaseController
{
    @Autowired
    private IMesEmployeeService employeeService;

    /**
     * 获取员工列表
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:employee:list')")
    @GetMapping("/list")
    public TableDataInfo list(MesEmployee employee)
    {
        startPage();
        List<MesEmployee> list = employeeService.selectEmployeeList(employee);
        return getDataTable(list);
    }

    @Log(title = "员工管理", businessType = BusinessType.EXPORT)
    @PreAuthorize("@ss.hasPermi('mes:basedata:employee:export')")
    @PostMapping("/export")
    public void export(HttpServletResponse response, MesEmployee employee)
    {
        List<MesEmployee> list = employeeService.selectEmployeeList(employee);
        ExcelUtil<MesEmployee> util = new ExcelUtil<MesEmployee>(MesEmployee.class);
        util.exportExcel(response, list, "员工数据");
    }

    /**
     * 根据员工ID获取详细信息
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:employee:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable Long id)
    {
        return success(employeeService.selectEmployeeById(id));
    }

    /**
     * 新增员工
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:employee:add')")
    @Log(title = "员工管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody MesEmployee employee)
    {
        if (!employeeService.checkEmpCodeUnique(employee))
        {
            return error("新增员工'" + employee.getEmpName() + "'失败，员工编号已存在");
        }
        employee.setCreateBy(getUsername());
        return toAjax(employeeService.insertEmployee(employee));
    }

    /**
     * 修改员工
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:employee:edit')")
    @Log(title = "员工管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody MesEmployee employee)
    {
        if (!employeeService.checkEmpCodeUnique(employee))
        {
            return error("修改员工'" + employee.getEmpName() + "'失败，员工编号已存在");
        }
        employee.setUpdateBy(getUsername());
        return toAjax(employeeService.updateEmployee(employee));
    }

    /**
     * 删除员工
     */
    @PreAuthorize("@ss.hasPermi('mes:basedata:employee:remove')")
    @Log(title = "员工管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{ids}")
    public AjaxResult remove(@PathVariable Long[] ids)
    {
        return toAjax(employeeService.deleteEmployeeByIds(ids));
    }
}
