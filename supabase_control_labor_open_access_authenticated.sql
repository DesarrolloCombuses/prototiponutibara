-- Permite usar Control Labores a cualquier usuario autenticado
-- Mantiene Import/Auditoria para "control" solo en frontend.

begin;

-- COLABORADORES: lectura para todos autenticados
drop policy if exists control_colab_select on public.control_colaboradores;
create policy control_colab_select
on public.control_colaboradores
for select
to authenticated
using (true);

-- PROGRAMACION: lectura para todos autenticados
drop policy if exists control_prog_select on public.control_programacion;
create policy control_prog_select
on public.control_programacion
for select
to authenticated
using (true);

-- LABORES: lectura para todos autenticados
drop policy if exists control_lab_select on public.control_labores;
create policy control_lab_select
on public.control_labores
for select
to authenticated
using (true);

-- LABORES: insertar solo sus propios registros
drop policy if exists control_lab_insert on public.control_labores;
create policy control_lab_insert
on public.control_labores
for insert
to authenticated
with check (created_by = auth.uid());

-- LABORES: actualizar solo sus propios registros
drop policy if exists control_lab_update on public.control_labores;
create policy control_lab_update
on public.control_labores
for update
to authenticated
using (created_by = auth.uid())
with check (created_by = auth.uid());

commit;

