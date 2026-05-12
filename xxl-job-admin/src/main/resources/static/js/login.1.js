$(function(){

	// Custom sub-system multi-select
	(function(){
		var data = (typeof subSystemsData !== 'undefined' && Array.isArray(subSystemsData)) ? subSystemsData : [];
		if (!data.length) { $('#subSystemGroup').hide(); return; }

		var $wrap = $('#subSelectWrap');
		var $box  = $('#subSelectBox');
		var $tags = $('#subTags');
		var $hint = $('#subHint');
		var $drop = $('#subDropdown');
		var sel   = {};

		// Pre-select all items
		$.each(data, function(_, item){ sel[String(item.id)] = item; });

		// Build dropdown list
		$drop.append('<div class="sub-dropdown-hd">选择子系统</div>');
		$.each(data, function(_, item){
			var id = String(item.id);
			$drop.append(
				'<div class="sub-option is-selected" data-id="' + id + '">' +
				'<span class="sub-chk"></span>' +
				'<span>' + item.name + '</span>' +
				'</div>'
			);
		});

		function renderTags(){
			$tags.empty();
			var ids = Object.keys(sel);
			if (!ids.length){ $hint.show(); return; }
			$hint.hide();
			$.each(ids, function(_, id){
				$tags.append(
					'<span class="sub-tag">' +
					'<span>' + sel[id].name + '</span>' +
					'<span class="sub-tag-x" data-remove="' + id + '"><i class="fa fa-times"></i></span>' +
					'</span>'
				);
			});
		}

		function syncHidden(){
			var ids = Object.keys(sel);
			$('#subIdHidden').val(ids.join(','));
		}

		// Remove tag via × button
		$tags.on('click', '.sub-tag-x', function(e){
			e.stopPropagation();
			var id = String($(this).data('remove'));
			delete sel[id];
			$drop.find('[data-id="' + id + '"]').removeClass('is-selected');
			renderTags(); syncHidden();
		});

		// Toggle option in dropdown
		$drop.on('click', '.sub-option', function(){
			var id = String($(this).data('id'));
			if (sel[id]){
				delete sel[id];
				$(this).removeClass('is-selected');
			} else {
				$.each(data, function(_, item){
					if (String(item.id) === id){ sel[id] = item; return false; }
				});
				$(this).addClass('is-selected');
			}
			renderTags(); syncHidden();
		});

		// Open / close dropdown
		$box.on('click', function(e){
			if ($(e.target).closest('.sub-tag-x').length) return;
			if ($drop.is(':visible')){
				$drop.stop(true,true).fadeOut(150);
				$box.removeClass('is-open');
			} else {
				$drop.stop(true,true).fadeIn(180);
				$box.addClass('is-open');
			}
		});

		// Close on outside click
		$(document).on('click.subSel', function(e){
			if ($drop.is(':visible') && !$wrap.is(e.target) && !$wrap.has(e.target).length){
				$drop.stop(true,true).fadeOut(150);
				$box.removeClass('is-open');
			}
		});

		// subSystemsHidden always carries all available data (unchanged from original)
		$('#subSystemsHidden').val(JSON.stringify(data));
		renderTags();
		syncHidden();
	})();

	// input iCheck
    $('input').iCheck({
      checkboxClass: 'icheckbox_square-blue',
      radioClass: 'iradio_square-blue',
      increaseArea: '20%' // optional
    });

    $("#loginForm").keypress(function(event) {
        let keycode = event.which || event.keyCode;
        if (keycode == '13') {
            $("#loginForm").submit()
        }
    })

	// login Form Valid
	var loginFormValid = $("#loginForm").validate({
		errorElement : 'span',
        errorClass : 'help-block',
        focusInvalid : true,
        rules : {
        	userName : {
        		required : true ,
                minlength: 4,
                maxlength: 20
            },
            password : {
            	required : true ,
                minlength: 4,
                maxlength: 20
            }
        },
        messages : {
        	userName : {
                required  : I18n.login_username_empty,
                minlength : I18n.login_username_lt_4
            },
            password : {
            	required  : I18n.login_password_empty  ,
                minlength : I18n.login_password_lt_4
                /*,maxlength:"登录密码不应超过20位"*/
            }
        },
		highlight : function(element) {
            $(element).closest('.form-group').addClass('has-error');
        },
        success : function(label) {
            label.closest('.form-group').removeClass('has-error');
            label.remove();
        },
        errorPlacement : function(error, element) {
            element.parent('div').append(error);
        },
        submitHandler : function(form) {
            let spkParam=new URLSearchParams()
            let cpk=Sm2.generateKeyPairHex()
            spkParam.set('pk',cpk.publicKey)
            spkParam.set('sign',Sm3.sm3(spkParam.get('pk')))
            $.post(base_url + "/spk",spkParam.toString() , function(data, status) {
                if (data.code == "200") {
                    let publicKey=Sm2.doDecrypt(data.content,cpk.privateKey,1)
                    let sign=Sm3.sm3(publicKey)

                    let param=$("#loginForm").serialize()
                    let searchParams=new URLSearchParams(param)
                    let password=searchParams.get("password")
                    password=Sm2.doEncrypt(password,publicKey,1)
                    searchParams.set('password',password)
                    searchParams.set('sign',sign)
                    param=searchParams.toString()
                    $.post(base_url + "/login",param , function(data, status) {
                        if (data.code == "200") {
                            layer.msg( I18n.login_success );
                            setTimeout(function(){
                                window.location.href = base_url + "/";
                            }, 500);
                        } else {
                            layer.open({
                                title: I18n.system_tips,
                                btn: [ I18n.system_ok ],
                                content: (data.msg || I18n.login_fail ),
                                icon: '2'
                            });
                        }
                    });
                }else{
                    layer.open({
                        title: I18n.system_tips,
                        btn: [ I18n.system_ok ],
                        content: (data.msg || I18n.login_fail ),
                        icon: '2'
                    });
                }
            })
		}
	});
});
