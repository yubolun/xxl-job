<!DOCTYPE html>
<html>
<head>
  	<#import "./common/common.macro.ftl" as netCommon>
	<@netCommon.commonStyle />
    <link rel="stylesheet" href="${request.contextPath}/static/adminlte/plugins/iCheck/square/blue.css">
	<title>${I18n.admin_name}</title>
	<style>
		.login-footer{
			position: fixed;
			width: 100%;
			bottom: 0;
			left: 0;
			right: 0;
			margin-left: 0;
			background: linear-gradient(90deg, rgba(255,255,255,0.7), transparent,rgba(255,255,255,0.7));
			border-radius: 18px 18px 0 0;
			border: none;
			background-size: 300%;
			animation: aniHtml 13s infinite;
		}

		/* ── Sub-system custom multi-select ── */
		.sub-select-wrap { position: relative; width: 100%; }

		.sub-select-box {
			display: flex;
			align-items: center;
			flex-wrap: wrap;
			gap: 5px;
			min-height: 38px;
			padding: 5px 10px;
			background: rgba(255,255,255,.18);
			border: 1.5px solid rgba(255,255,255,.45);
			border-radius: 6px;
			cursor: pointer;
			transition: border-color .2s, box-shadow .2s, background .2s;
			box-shadow: 0 1px 4px rgba(0,0,0,.06), inset 0 1px 0 rgba(255,255,255,.3);
		}
		.sub-select-box:hover {
			border-color: rgba(255,255,255,.75);
			background: rgba(255,255,255,.25);
		}
		.sub-select-box.is-open {
			border-color: rgba(52,152,219,.75);
			box-shadow: 0 0 0 3px rgba(52,152,219,.18), inset 0 1px 0 rgba(255,255,255,.3);
		}

		.sub-tags {
			display: flex;
			flex-wrap: wrap;
			gap: 5px;
			flex: 1;
			min-width: 0;
		}
		.sub-hint {
			flex: 1;
			color: rgba(50,50,50,.5);
			font-size: 13px;
			pointer-events: none;
			white-space: nowrap;
		}
		.sub-arrow {
			color: rgba(50,50,50,.48);
			font-size: 11px;
			flex-shrink: 0;
			margin-left: auto;
			padding-left: 6px;
			transition: transform .22s ease;
			pointer-events: none;
		}
		.sub-select-box.is-open .sub-arrow { transform: rotate(180deg); }

		.sub-tag {
			display: inline-flex;
			align-items: center;
			gap: 4px;
			padding: 2px 7px 2px 10px;
			background: linear-gradient(135deg, rgba(41,128,185,.85), rgba(52,152,219,.68));
			border: 1px solid rgba(255,255,255,.32);
			border-radius: 20px;
			color: #fff;
			font-size: 12px;
			font-weight: 500;
			letter-spacing: .2px;
			box-shadow: 0 1px 4px rgba(41,128,185,.3);
			animation: tagPop .18s cubic-bezier(.175,.885,.32,1.275);
			white-space: nowrap;
		}
		@keyframes tagPop {
			0%  { opacity:0; transform:scale(.65); }
			100%{ opacity:1; transform:scale(1); }
		}
		.sub-tag-x {
			cursor: pointer;
			font-size: 10px;
			opacity: .72;
			width: 15px;
			height: 15px;
			border-radius: 50%;
			display: flex;
			align-items: center;
			justify-content: center;
			transition: opacity .15s, background .15s;
		}
		.sub-tag-x:hover { opacity: 1; background: rgba(255,255,255,.25); }

		.sub-dropdown {
			display: none;
			position: absolute;
			top: calc(100% + 5px);
			left: 0; right: 0;
			z-index: 9999;
			background: rgba(252,254,255,.96);
			border: 1px solid rgba(180,210,240,.8);
			border-radius: 8px;
			box-shadow: 0 10px 32px rgba(0,0,0,.18), 0 2px 6px rgba(0,0,0,.08);
			overflow: hidden;
			max-height: 220px;
			overflow-y: auto;
		}
		.sub-dropdown::-webkit-scrollbar { width: 5px; }
		.sub-dropdown::-webkit-scrollbar-track { background: rgba(0,0,0,.04); }
		.sub-dropdown::-webkit-scrollbar-thumb { background: rgba(52,152,219,.35); border-radius: 3px; }
		.sub-dropdown::-webkit-scrollbar-thumb:hover { background: rgba(52,152,219,.6); }

		.sub-dropdown-hd {
			padding: 7px 14px;
			background: rgba(52,152,219,.07);
			border-bottom: 1px solid rgba(52,152,219,.1);
			font-size: 11px;
			color: rgba(41,128,185,.9);
			font-weight: 700;
			letter-spacing: .6px;
			text-transform: uppercase;
		}
		.sub-option {
			display: flex;
			align-items: center;
			gap: 10px;
			padding: 9px 14px;
			cursor: pointer;
			font-size: 13px;
			color: #2c3e50;
			border-bottom: 1px solid rgba(0,0,0,.04);
			transition: background .13s;
		}
		.sub-option:last-child { border-bottom: none; }
		.sub-option:hover { background: rgba(52,152,219,.1); }
		.sub-option.is-selected { color: #2471a3; background: rgba(52,152,219,.06); }

		.sub-chk {
			width: 16px;
			height: 16px;
			border-radius: 4px;
			border: 1.5px solid rgba(52,152,219,.4);
			flex-shrink: 0;
			position: relative;
			transition: all .15s;
			background: transparent;
		}
		.sub-option.is-selected .sub-chk {
			background: #3498db;
			border-color: #3498db;
		}
		.sub-option.is-selected .sub-chk::after {
			content: '';
			position: absolute;
			left: 4px; top: 1px;
			width: 5px; height: 9px;
			border: 2px solid #fff;
			border-top: none; border-left: none;
			transform: rotate(45deg);
		}
	</style>
</head>
<body class="hold-transition login-page">
	<div class="login-box">
		<div class="login-logo">
			<a>任务调度中心</a>
		</div>
		<form id="loginForm" method="post" >
			<div class="login-box-body">
				<p class="login-box-msg">${I18n.admin_name}</p>
				<div class="form-group" id="subSystemGroup">
					<div class="sub-select-wrap" id="subSelectWrap">
						<div class="sub-select-box" id="subSelectBox">
							<div class="sub-tags" id="subTags"></div>
							<span class="sub-hint" id="subHint">请选择子系统</span>
							<span class="sub-arrow"><i class="fa fa-chevron-down"></i></span>
						</div>
						<div class="sub-dropdown" id="subDropdown"></div>
					</div>
					<input type="hidden" name="subId" id="subIdHidden" >
					<input type="hidden" name="subSystems" id="subSystemsHidden" >
				</div>
				<div class="form-group has-feedback">
	            	<input type="text" name="userName" class="form-control" placeholder="${I18n.login_username_placeholder}"  maxlength="20" >
	            	<span class="glyphicon glyphicon-envelope form-control-feedback"></span>
				</div>
	          	<div class="form-group has-feedback">
	            	<input type="password" name="password" class="form-control" placeholder="${I18n.login_password_placeholder}"  maxlength="20" >
	            	<span class="glyphicon glyphicon-lock form-control-feedback"></span>
	          	</div>
				<div class="row">
					<div class="col-xs-8">
		              	<div class="checkbox icheck">
		                	<label>
		                  		<input type="checkbox" name="ifRemember" > &nbsp; ${I18n.login_remember_me}
		                	</label>
						</div>
		            </div><!-- /.col -->
		            <div class="col-xs-4">
						<button type="submit" class="btn btn-primary btn-block btn-flat">${I18n.login_btn}</button>
					</div>
				</div>
			</div>
		</form>
	</div>

<#--	<footer class="main-footer login-footer">-->
<#--		Powered by <b>XXL-JOB</b> ${I18n.admin_version}-->
<#--		<div class="pull-right hidden-xs">-->
<#--			<strong>Copyright &copy; 2015-${.now?string('yyyy')} &nbsp;-->
<#--				<a href="https://www.xuxueli.com/" target="_blank" >xuxueli</a>-->
<#--				&nbsp;-->
<#--				<a href="https://github.com/xuxueli/xxl-job" target="_blank" >github</a>-->
<#--			</strong><!-- All rights reserved. &ndash;&gt;-->
<#--		</div>-->
<#--	</footer>-->
<@netCommon.commonScript />
<script src="${request.contextPath}/static/plugins/com/antherd/sm-crypto-0.3.2/sm3.js"></script>
<script src="${request.contextPath}/static/plugins/com/antherd/sm-crypto-0.3.2/sm2.js"></script>
<script src="${request.contextPath}/static/adminlte/plugins/iCheck/icheck.min.js"></script>
<script>
var subSystemsData = [];
<#if subSystems?? && subSystems?has_content>
try { subSystemsData = JSON.parse('${subSystems?js_string}'); } catch(e) {}
</#if>
</script>
<script src="${request.contextPath}/static/js/login.1.js"></script>

</body>
</html>
