(function () {
    'use strict';

    var form = document.getElementById('registerForm');
    var userId = document.getElementById('userId');
    var userPass = document.getElementById('userPass');
    var userPassConfirm = document.getElementById('userPassConfirm');
    var checkIdButton = document.getElementById('checkIdButton');
    var idMessage = document.getElementById('idMessage');
    var checkedId = '';

    function showIdMessage(message, type) {
        idMessage.textContent = message;
        idMessage.className = 'validation-message' + (type ? ' is-' + type : '');
    }

    userId.addEventListener('input', function () {
        checkedId = '';
        showIdMessage('아이디가 변경되었습니다. 중복 확인을 다시 해주세요.', '');
    });

    checkIdButton.addEventListener('click', function () {
        var id = userId.value.trim();
        userId.value = id;

        if (!userId.checkValidity()) {
            userId.reportValidity();
            return;
        }

        checkIdButton.disabled = true;
        showIdMessage('아이디를 확인하고 있습니다.', '');

        fetch(form.getAttribute('data-id-check-url'), {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'},
            body: 'userId=' + encodeURIComponent(id)
        })
        .then(function (response) {
            if (!response.ok) throw new Error('request failed');
            return response.json();
        })
        .then(function (result) {
            if (Number(result) === 0) {
                checkedId = id;
                showIdMessage('사용할 수 있는 아이디입니다.', 'success');
            } else {
                checkedId = '';
                showIdMessage('이미 사용 중인 아이디입니다.', 'error');
                userId.focus();
            }
        })
        .catch(function () {
            checkedId = '';
            showIdMessage('중복 확인 중 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.', 'error');
        })
        .then(function () {
            checkIdButton.disabled = false;
        });
    });

    form.addEventListener('submit', function (event) {
        if (checkedId !== userId.value.trim()) {
            event.preventDefault();
            showIdMessage('아이디 중복 확인이 필요합니다.', 'error');
            userId.focus();
            return;
        }

        if (userPass.value !== userPassConfirm.value) {
            event.preventDefault();
            userPassConfirm.setCustomValidity('비밀번호가 일치하지 않습니다.');
            userPassConfirm.reportValidity();
            userPassConfirm.focus();
        } else {
            userPassConfirm.setCustomValidity('');
        }
    });

    userPassConfirm.addEventListener('input', function () {
        userPassConfirm.setCustomValidity('');
    });
}());

