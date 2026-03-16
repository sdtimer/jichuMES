package com.ruoyi.basedata.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.basedata.domain.MesEmployee;
import com.ruoyi.basedata.mapper.MesEmployeeMapper;
import com.ruoyi.basedata.service.IMesEmployeeService;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;

/**
 * 员工信息 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesEmployeeServiceImpl implements IMesEmployeeService
{
    @Autowired
    private MesEmployeeMapper employeeMapper;

    @Override
    public List<MesEmployee> selectEmployeeList(MesEmployee employee)
    {
        return employeeMapper.selectEmployeeList(employee);
    }

    @Override
    public MesEmployee selectEmployeeById(Long id)
    {
        return employeeMapper.selectEmployeeById(id);
    }

    @Override
    public boolean checkEmpCodeUnique(MesEmployee employee)
    {
        Long id = StringUtils.isNull(employee.getId()) ? -1L : employee.getId();
        MesEmployee info = employeeMapper.checkEmpCodeUnique(employee.getEmpCode());
        if (StringUtils.isNotNull(info) && info.getId().longValue() != id.longValue())
        {
            return false;
        }
        return true;
    }

    @Override
    public int insertEmployee(MesEmployee employee)
    {
        return employeeMapper.insertEmployee(employee);
    }

    @Override
    public int updateEmployee(MesEmployee employee)
    {
        return employeeMapper.updateEmployee(employee);
    }

    @Override
    public int deleteEmployeeByIds(Long[] ids)
    {
        for (Long id : ids)
        {
            MesEmployee employee = employeeMapper.selectEmployeeById(id);
            if (employee == null)
            {
                throw new ServiceException("员工不存在");
            }
            int workOrderRefs = employeeMapper.countWorkOrderRefsByEmployeeId(id);
            int workReportRefs = employeeMapper.countWorkReportRefsByEmployeeId(id);
            if (workOrderRefs > 0 || workReportRefs > 0)
            {
                throw new ServiceException(String.format(
                    "员工【%s】已被工单/报工引用（工单:%d, 报工:%d），不允许删除",
                    employee.getEmpCode(), workOrderRefs, workReportRefs));
            }
        }
        return employeeMapper.deleteEmployeeByIds(ids);
    }
}
