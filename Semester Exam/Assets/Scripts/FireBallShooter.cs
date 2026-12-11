
using UnityEngine;
using UnityEngine.InputSystem;
using RealSpellsDemo;

public class FireballShooter : MonoBehaviour
{
    public Camera playerCamera;
    public SpellCaster spellCaster;

    public float fireRate = 0.5f;

    private float nextFireTime;

    void Update()
    {
        if (Mouse.current != null &&
            Mouse.current.leftButton.isPressed &&
            Time.time >= nextFireTime)
        {
            ShootFireball();
            nextFireTime = Time.time + fireRate;
        }
    }

    void ShootFireball()
    {
        if (playerCamera == null || spellCaster == null)
            return;

        Ray ray = playerCamera.ViewportPointToRay(
            new Vector3(0.5f, 0.5f, 0f)
        );

        Vector3 targetPoint = ray.GetPoint(100f);

        if (Physics.Raycast(ray, out RaycastHit hit, 100f))
        {
            targetPoint = hit.point;
        }

        spellCaster.CastAt(targetPoint);
    }
}