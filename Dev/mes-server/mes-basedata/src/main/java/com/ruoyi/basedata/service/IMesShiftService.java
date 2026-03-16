package com.ruoyi.basedata.service;

import java.util.List;
import com.ruoyi.basedata.domain.MesShift;

/**
 * 班次信息 服务层
 * 
 * @author liansu
 */
public interface IMesShiftService
{
    /**
     * 查询班次列表
     */
    public List<MesShift> selectShiftList(MesShift shift);

    /**
     * 查询所有班次
     */
    public List<MesShift> selectShiftAll();

    /**
     * 通过班次ID查询班次信息
     */
    public MesShift selectShiftById(Long id);

    /**
     * 校验班次编码是否唯一
     */
    public boolean checkShiftCodeUnique(MesShift shift);

    /**
     * 新增班次
     */
    public int insertShift(MesShift shift);

    /**
     * 修改班次
     */
    public int updateShift(MesShift shift);

    /**
     * 批量删除班次
     */
    public int deleteShiftByIds(Long[] ids);
}
