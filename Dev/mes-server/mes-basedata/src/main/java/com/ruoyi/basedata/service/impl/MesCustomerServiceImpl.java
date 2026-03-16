package com.ruoyi.basedata.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.basedata.domain.MesCustomer;
import com.ruoyi.basedata.mapper.MesCustomerMapper;
import com.ruoyi.basedata.service.IMesCustomerService;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;

/**
 * 客户信息 服务层实现
 * 
 * @author liansu
 */
@Service
public class MesCustomerServiceImpl implements IMesCustomerService
{
    @Autowired
    private MesCustomerMapper customerMapper;

    @Override
    public List<MesCustomer> selectCustomerList(MesCustomer customer)
    {
        return customerMapper.selectCustomerList(customer);
    }

    @Override
    public MesCustomer selectCustomerById(Long id)
    {
        return customerMapper.selectCustomerById(id);
    }

    @Override
    public boolean checkCustomerCodeUnique(MesCustomer customer)
    {
        Long id = StringUtils.isNull(customer.getId()) ? -1L : customer.getId();
        MesCustomer info = customerMapper.checkCustomerCodeUnique(customer.getCustomerCode());
        if (StringUtils.isNotNull(info) && info.getId().longValue() != id.longValue())
        {
            return false;
        }
        return true;
    }

    @Override
    public int insertCustomer(MesCustomer customer)
    {
        return customerMapper.insertCustomer(customer);
    }

    @Override
    public int updateCustomer(MesCustomer customer)
    {
        return customerMapper.updateCustomer(customer);
    }

    @Override
    public int deleteCustomerByIds(Long[] ids)
    {
        for (Long id : ids)
        {
            int count = customerMapper.countOrderByCustomerId(id);
            if (count > 0)
            {
                MesCustomer customer = customerMapper.selectCustomerById(id);
                throw new ServiceException(String.format("客户'%s'已被%d个生产订单引用，无法删除",
                    customer.getCustomerName(), count));
            }
        }
        return customerMapper.deleteCustomerByIds(ids);
    }
}
