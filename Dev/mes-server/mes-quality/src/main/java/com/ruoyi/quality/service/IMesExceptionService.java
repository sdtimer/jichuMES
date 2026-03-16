package com.ruoyi.quality.service;

import java.util.List;
import com.ruoyi.quality.domain.MesException;

/**
 * 异常记录Service接口
 * 
 * @author liansu
 */
public interface IMesExceptionService
{
    /**
     * 查询异常记录列表
     */
    public List<MesException> selectExceptionList(MesException exception);

    /**
     * 根据ID查询异常记录
     */
    public MesException selectExceptionById(Long id);

    /**
     * 查询未关闭的异常记录
     */
    public List<MesException> selectOpenExceptions();

    /**
     * 上报异常
     */
    public int reportException(MesException exception);

    /**
     * 分配异常处理人
     */
    public int assignException(MesException exception);

    /**
     * 处理异常
     */
    public int handleException(MesException exception);

    /**
     * 关闭异常
     */
    public int closeException(Long id);

    /**
     * 删除异常记录
     */
    public int deleteExceptionByIds(Long[] ids);

    /**
     * 根据ID删除单个异常记录
     */
    public int deleteExceptionById(Long id);

    /**
     * 按状态统计异常记录数
     */
    public int countByStatus(String status);

    /**
     * 统计异常记录总数
     */
    public int countAll();
}
