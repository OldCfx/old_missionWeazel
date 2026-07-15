window.addEventListener('message', function (event) {
    if (event.data.action === 'open') {
        document.getElementById('target-image').src = 'https://docs-backend.fivem.net/peds/' + event.data.model + '.webp';
        document.getElementById('app').style.display = 'flex';
    }
});

document.getElementById('btn-accept').addEventListener('click', function () {
    document.getElementById('app').style.display = 'none';
    fetch('https://old_missionWeazel/acceptMission', {
        method: 'POST',
        body: JSON.stringify({})
    });
});

document.getElementById('btn-cancel').addEventListener('click', function () {
    document.getElementById('app').style.display = 'none';
    fetch('https://old_missionWeazel/closeUI', {
        method: 'POST',
        body: JSON.stringify({})
    });
});

document.onkeyup = function (data) {
    if (data.key === 'Escape') {
        document.getElementById('app').style.display = 'none';
        fetch('https://old_missionWeazel/closeUI', {
            method: 'POST',
            body: JSON.stringify({})
        });
    }
};