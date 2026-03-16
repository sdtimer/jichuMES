package com.ruoyi.basedata.service;

import java.util.List;
import com.ruoyi.basedata.domain.MesCustomer;

/**
 * 客户信息 服务层
 * 
 * @author liansu
 */
public interface IMesCustomerService
{
    /**
     * 查询客户列表
     */
    public List<MesCustomer> selectCustomerList(MesCustomer customer);

    /**
     * 通过客户ID查询客户信息
     */
    public MesCustomer selectCustomerById(Long id);

    /**
     * 校验客户编码是否唯一
     */
    public boolean checkCustomerCodeUnique(MesCustomer customer);

    /**
     * 新增客户
     */
    public int insertCustomer(MesCustomer customer);

    /**
     * 修改客户
     */
    public int updateCustomer(MesCustomer customer);

    /**
     * 批量删除客户
     */
    public int deleteCustomerByIds(Long[] ids);
}
