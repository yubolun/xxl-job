package com.xxl.job.admin.controller;

import com.antherd.smcrypto.sm2.Keypair;
import com.antherd.smcrypto.sm2.Sm2;
import com.antherd.smcrypto.sm3.Sm3;
import com.xxl.job.admin.controller.annotation.PermissionLimit;
import com.xxl.job.admin.controller.interceptor.PermissionInterceptor;
import com.xxl.job.admin.core.model.XxlJobUser;
import com.xxl.job.admin.core.util.I18nUtil;
import com.xxl.job.admin.security.SecurityContext;
import com.xxl.job.admin.service.impl.LoginService;
import com.xxl.job.admin.service.XxlJobService;
import com.xxl.job.core.biz.model.ReturnT;
import org.springframework.beans.propertyeditors.CustomDateEditor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.WebDataBinder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.view.RedirectView;

import javax.annotation.Resource;
import javax.script.ScriptException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.text.SimpleDateFormat;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import java.util.Map;

/**
 * index controller
 * @author xuxueli 2015-12-19 16:13:16
 */
@Controller
public class IndexController {

	@Resource
	private XxlJobService xxlJobService;
	@Resource
	private LoginService loginService;


	@RequestMapping("/")
	public String index(HttpServletRequest request, Model model) {

		XxlJobUser loginUser = PermissionInterceptor.getLoginUser(request);
		List<String> subIdList = loginUser != null ? loginUser.getSubIdList() : null;
		Map<String, Object> dashboardMap = xxlJobService.dashboardInfo(subIdList);
		model.addAllAttributes(dashboardMap);
		if (loginUser != null && StringUtils.hasText(loginUser.getSubSystems())) {
			model.addAttribute("subSystems", loginUser.getSubSystems());
		}

		return "index";
	}

    @RequestMapping("/chartInfo")
	@ResponseBody
	public ReturnT<Map<String, Object>> chartInfo(HttpServletRequest request,
												  @RequestParam("startDate") Date startDate,
												  @RequestParam("endDate") Date endDate,
												  @RequestParam(value = "subId", required = false) String subId) {
        XxlJobUser loginUser = PermissionInterceptor.getLoginUser(request);
        List<String> subIdList;
        if (StringUtils.hasText(subId)) {
            subIdList = Collections.singletonList(subId);
        } else {
            subIdList = loginUser != null ? loginUser.getSubIdList() : null;
        }
        ReturnT<Map<String, Object>> chartInfo = xxlJobService.chartInfo(startDate, endDate, subIdList);
        return chartInfo;
    }

	@RequestMapping("/dashboardInfo")
	@ResponseBody
	public ReturnT<Map<String, Object>> dashboardInfo(HttpServletRequest request,
													  @RequestParam(value = "subId", required = false) String subId) {
		XxlJobUser loginUser = PermissionInterceptor.getLoginUser(request);
		List<String> subIdList;
		if (StringUtils.hasText(subId)) {
			subIdList = Collections.singletonList(subId);
		} else {
			subIdList = loginUser != null ? loginUser.getSubIdList() : null;
		}
		Map<String, Object> dashboardMap = xxlJobService.dashboardInfo(subIdList);
		return new ReturnT<>(dashboardMap);
	}

	@RequestMapping("/toLogin")
	@PermissionLimit(limit=false)
	public ModelAndView toLogin(HttpServletRequest request, HttpServletResponse response, ModelAndView modelAndView,
								@RequestParam(value = "auto", required = false) String auto) {
		if (loginService.ifLogin(request, response) != null) {
			modelAndView.setView(new RedirectView("/",true,false));
			return modelAndView;
		}
		return new ModelAndView("login");
		if (StringUtils.hasText(auto)) {
			auto = auto.replace(" ", "+");
			try {
				if (loginService.autoLogin(request, response, auto)) {
					modelAndView.setView(new RedirectView("/",true,false));
					return modelAndView;
				}
			} catch (Exception ignored) {
			}
			String subSystems = loginService.parseAutoSubSystems(auto);
			if (StringUtils.hasText(subSystems)) {
				modelAndView.addObject("subSystems", subSystems);
			}
		}
		modelAndView.setViewName("login");
		return modelAndView;
	}


	@RequestMapping(value="spk", method=RequestMethod.POST)
	@ResponseBody
	@PermissionLimit(limit=false)
	public ReturnT<String> getServerPublicKey(HttpServletRequest request, HttpServletResponse response,
											  @RequestParam("pk") String pk,
											  @RequestParam("sign") String sign) throws ScriptException {
		if(!StringUtils.hasLength(pk) || !StringUtils.hasLength(sign)){
			return new ReturnT<String>(500, I18nUtil.getString("system_fail"));
		}
		if(!Sm3.sm3(pk).equals(sign)){
			return new ReturnT<String>(500, I18nUtil.getString("system_fail"));
		}
		Keypair keypair = SecurityContext.getInstance().currentKeypair();
		String publicKey = keypair.getPublicKey();
		String ret = Sm2.doEncrypt(publicKey, pk);
		return new ReturnT<>(ret);
	}

	@RequestMapping(value="login", method=RequestMethod.POST)
	@ResponseBody
	@PermissionLimit(limit=false)
	public ReturnT<String> loginDo(HttpServletRequest request, HttpServletResponse response,
                                   @RequestParam("userName") String userName,
                                   @RequestParam("password") String password,
                                   @RequestParam("sign") String sign,
                                   @RequestParam(value = "subId", required = false) String subId,
                                   @RequestParam(value = "subSystems", required = false) String subSystems,
                                   @RequestParam(value = "ifRemember", required = false) String ifRemember) throws ScriptException {
		Keypair keypair = SecurityContext.getInstance().findKeypair(sign);
		if(keypair==null){
			return new ReturnT<String>(500, I18nUtil.getString("login_param_unvalid"));
		}
		password=Sm2.doDecrypt(password,keypair.getPrivateKey());
		boolean ifRem = "on".equals(ifRemember);
		return loginService.login(request, response, userName, password, ifRem, subId, subSystems);
	}

	@RequestMapping(value="logout", method=RequestMethod.POST)
	@ResponseBody
	@PermissionLimit(limit=false)
	public ReturnT<String> logout(HttpServletRequest request, HttpServletResponse response){
		return loginService.logout(request, response);
	}

	@RequestMapping("/help")
	public String help() {

		/*if (!PermissionInterceptor.ifLogin(request)) {
			return "redirect:/toLogin";
		}*/

		return "help";
	}

	@InitBinder
	public void initBinder(WebDataBinder binder) {
		SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
		dateFormat.setLenient(false);
		binder.registerCustomEditor(Date.class, new CustomDateEditor(dateFormat, true));
	}

}
